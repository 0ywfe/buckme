"""Upscale one shard of video frames with Real-ESRGAN's realesr-animevideov3.

The network is SRVGGNetCompact, copied from xinntao/Real-ESRGAN
(realesrgan/archs/srvgg_arch.py) with the animevideov3 settings from that
repo's inference_realesrgan_video.py: 64 features, 16 convs, x4, PReLU.

Usage: python upscale.py <frames_dir> <out_dir> <shard> <shards> <weights> <out_width>
Frames are processed in name order; shard k of n takes every n-th frame from k.
Output is resized from x4 down to <out_width> (Lanczos) and saved as PNG.
"""
import pathlib
import sys

import numpy as np
import torch
from PIL import Image
from torch import nn
from torch.nn import functional as F


class SRVGGNetCompact(nn.Module):
    def __init__(self, num_in_ch=3, num_out_ch=3, num_feat=64, num_conv=16, upscale=4):
        super().__init__()
        self.upscale = upscale
        self.body = nn.ModuleList()
        self.body.append(nn.Conv2d(num_in_ch, num_feat, 3, 1, 1))
        self.body.append(nn.PReLU(num_parameters=num_feat))
        for _ in range(num_conv):
            self.body.append(nn.Conv2d(num_feat, num_feat, 3, 1, 1))
            self.body.append(nn.PReLU(num_parameters=num_feat))
        self.body.append(nn.Conv2d(num_feat, num_out_ch * upscale * upscale, 3, 1, 1))
        self.upsampler = nn.PixelShuffle(upscale)

    def forward(self, x):
        out = x
        for layer in self.body:
            out = layer(out)
        out = self.upsampler(out)
        return out + F.interpolate(x, scale_factor=self.upscale, mode="nearest")


def main() -> None:
    frames_dir, out_dir, shard, shards, weights, out_width = sys.argv[1:7]
    shard, shards, out_width = int(shard), int(shards), int(out_width)
    out = pathlib.Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)

    model = SRVGGNetCompact()
    state = torch.load(weights, map_location="cpu")
    model.load_state_dict(state.get("params", state), strict=True)
    model.eval()

    frames = sorted(pathlib.Path(frames_dir).glob("*.png"))[shard::shards]
    for i, path in enumerate(frames):
        img = Image.open(path).convert("RGB")
        pixels = torch.from_numpy(np.asarray(img, dtype=np.float32) / 255.0)
        tensor = pixels.permute(2, 0, 1).unsqueeze(0).contiguous()
        with torch.inference_mode():
            sr = model(tensor).clamp_(0, 1)
        arr = (sr[0].permute(1, 2, 0) * 255.0).round().to(torch.uint8).numpy()
        up = Image.fromarray(arr)
        h = round(up.height * out_width / up.width)
        up.resize((out_width, h - h % 2), Image.Resampling.LANCZOS).save(out / path.name)
        if i % 20 == 0:
            print(f"shard {shard}: {i + 1}/{len(frames)}", flush=True)


if __name__ == "__main__":
    main()

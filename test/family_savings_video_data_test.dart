import 'dart:io';

import 'package:buckme/presentation/video/family_savings_video_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('frame start times rise strictly and end before the duration', () {
    const starts = familySavingsVideoFrameStartsMs;
    expect(starts.first, 0);
    for (var i = 1; i < starts.length; i++) {
      expect(starts[i], greaterThan(starts[i - 1]));
    }
    expect(starts.last, lessThan(familySavingsVideoDurationMs));
  });

  test('every frame asset exists on disk', () {
    for (var i = 0; i < familySavingsVideoFrameStartsMs.length; i++) {
      expect(File(familySavingsVideoFrameAsset(i)).existsSync(), isTrue, reason: 'frame $i');
    }
  });

  test('lyric cues are ordered, non-overlapping and inside the video', () {
    const cues = familySavingsVideoCues;
    for (var i = 0; i < cues.length; i++) {
      expect(cues[i].endMs, greaterThan(cues[i].startMs));
      expect(cues[i].endMs, lessThanOrEqualTo(familySavingsVideoDurationMs));
      if (i > 0) expect(cues[i].startMs, greaterThanOrEqualTo(cues[i - 1].endMs));
    }
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'family_savings_video_data.dart';

/// "Family Savings Video": the in-game ad, replayed from a burst of photos of
/// it. Each frame is shown from its own capture time and the lyrics run as
/// subtitles (family_savings_video_data.dart). Tap to pause or resume; once it
/// ends, a tap replays it.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: familySavingsVideoDurationMs),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Decode every frame up front so playback never waits on a JPEG.
    final precaches = [
      for (var i = 0; i < familySavingsVideoFrameStartsMs.length; i++)
        precacheImage(AssetImage(familySavingsVideoFrameAsset(i)), context),
    ];
    Future.wait(precaches).whenComplete(() {
      if (mounted) _clock.forward();
    });
  }

  void _togglePlay() {
    if (_clock.isAnimating) {
      _clock.stop();
    } else if (_clock.value >= 1) {
      _clock.forward(from: 0);
    } else {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightOverlay,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _togglePlay,
          child: AnimatedBuilder(
            animation: _clock,
            builder: (context, _) {
              final ms = (_clock.value * familySavingsVideoDurationMs).round();
              final cue = _cueAt(ms);
              return Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      familySavingsVideoFrameAsset(_frameAt(ms)),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                  if (cue != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 40 + bottom,
                      child: _Subtitle(text: cue.text),
                    ),
                  Positioned(
                    left: 4,
                    right: 4,
                    bottom: 6 + bottom,
                    child: SizedBox(
                      height: 12,
                      child: CustomPaint(
                        painter: _ProgressPainter(_clock.value),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Index of the last frame whose start time is at or before [ms].
int _frameAt(int ms) {
  var lo = 0, hi = familySavingsVideoFrameStartsMs.length - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) >> 1;
    if (familySavingsVideoFrameStartsMs[mid] <= ms) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}

VideoCue? _cueAt(int ms) {
  for (final cue in familySavingsVideoCues) {
    if (ms >= cue.startMs && ms < cue.endMs) return cue;
  }
  return null;
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final track = RRect.fromLTRBR(
      0,
      cy - 4,
      size.width,
      cy + 4,
      const Radius.circular(4),
    );
    canvas.drawRRect(
      track,
      Paint()..color = AppColors.videoTrack.withValues(alpha: 0.9),
    );
    final x = 7 + (size.width - 14) * value;
    canvas.drawRRect(
      RRect.fromLTRBR(0, cy - 4, x, cy + 4, const Radius.circular(4)),
      Paint()..color = AppColors.videoPlayhead.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(x, cy),
      4,
      Paint()..color = AppColors.videoPlayhead,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.value != value;
}

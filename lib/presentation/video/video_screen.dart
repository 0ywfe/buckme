import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// "Family Savings Video": the in-game ad with its audio, cut from a capture
/// of the in-game phone (screen tracked, straightened and level-corrected).
/// Tap to pause or resume; once it ends, a tap replays it.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  static const asset = 'assets/video/family_savings.mp4';

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final VideoPlayerController _controller = VideoPlayerController.asset(
    VideoScreen.asset,
  );
  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      setState(() {});
      await _controller.play();
    } on PlatformException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _togglePlay() {
    final value = _controller.value;
    if (!value.isInitialized) return;
    if (value.isPlaying) {
      _controller.pause();
    } else if (value.position >= value.duration) {
      _controller.seekTo(Duration.zero).then((_) => _controller.play());
    } else {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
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
          child: Stack(
            children: [
              Positioned.fill(child: _video()),
              Positioned(
                left: 4,
                right: 4,
                bottom: 6 + bottom,
                child: SizedBox(
                  height: 12,
                  child: ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) => CustomPaint(
                      painter: _ProgressPainter(_fraction(value)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _video() {
    if (_error != null) {
      return const Center(
        child: Text('Video unavailable', style: TextStyle(color: Colors.white)),
      );
    }
    final value = _controller.value;
    if (!value.isInitialized) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: value.size.width,
        height: value.size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }
}

double _fraction(VideoPlayerValue value) {
  final total = value.duration.inMilliseconds;
  if (total <= 0) return 0;
  return (value.position.inMilliseconds / total).clamp(0.0, 1.0);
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

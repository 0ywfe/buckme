import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// "Video del conto di risparmio per famiglie" (8003).
///
/// Only the first frame is known: it is rebuilt as a vector scene with a
/// simulated progress bar. When the MP4 is provided (docs/02 §C8) replace
/// [_SkyScene] with a `video_player` widget, keeping the same chrome.
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  /// Placeholder duration until the real video is available.
  static const mockDuration = Duration(seconds: 30);

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: VideoScreen.mockDuration)..forward();

  void _togglePlay() {
    if (_progress.isAnimating) {
      _progress.stop();
    } else if (_progress.value < 1) {
      _progress.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightOverlay,
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _togglePlay,
          child: Stack(
            children: [
              const Positioned.fill(child: RepaintBoundary(child: _SkyScene())),
              Positioned(
                left: 4,
                right: 4,
                bottom: 6 + bottom,
                child: _ProgressBar(progress: _progress),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) => CustomPaint(painter: _ProgressPainter(progress.value)),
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
    final track = RRect.fromLTRBR(0, cy - 4, size.width, cy + 4, const Radius.circular(4));
    canvas.drawRRect(track, Paint()..color = AppColors.videoTrack.withValues(alpha: 0.9));
    final x = 7 + (size.width - 14) * value;
    canvas.drawRRect(
      RRect.fromLTRBR(0, cy - 4, x, cy + 4, const Radius.circular(4)),
      Paint()..color = AppColors.videoPlayhead.withValues(alpha: 0.35),
    );
    canvas.drawCircle(Offset(x, cy), 4, Paint()..color = AppColors.videoPlayhead);
  }

  @override
  bool shouldRepaint(_ProgressPainter old) => old.value != value;
}

/// First frame of the video: pink sky, violet sun, cream clouds.
class _SkyScene extends StatelessWidget {
  const _SkyScene();

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _SkyPainter());
}

class _SkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.skyTop, AppColors.skyBottom],
        ).createShader(Offset.zero & size),
    );
    canvas.drawCircle(Offset(w * 0.73, h * 0.24), w * 0.135, Paint()..color = AppColors.sun);

    final cloud = Paint()..color = AppColors.cloud;
    _cloud(canvas, cloud, left: -w * 0.05, bottom: h * 0.455, width: w * 0.58);
    _cloud(canvas, cloud, left: w * 0.6, bottom: h * 0.62, width: w * 0.33);
    _cloud(canvas, cloud, left: w * 0.09, bottom: h * 0.695, width: w * 0.2);
    _cloud(canvas, cloud, left: w * 0.38, bottom: h * 1.01, width: w * 0.36);
  }

  /// Flat-bottomed cartoon cloud: three domes on a rounded base.
  void _cloud(Canvas canvas, Paint paint, {required double left, required double bottom, required double width}) {
    final base = width * 0.2;
    final path = Path()
      ..addRRect(RRect.fromLTRBR(left, bottom - base, left + width, bottom, Radius.circular(base / 2)))
      ..addOval(Rect.fromCircle(center: Offset(left + width * 0.24, bottom - base * 1.05), radius: width * 0.17))
      ..addOval(Rect.fromCircle(center: Offset(left + width * 0.5, bottom - base * 1.55), radius: width * 0.25))
      ..addOval(Rect.fromCircle(center: Offset(left + width * 0.77, bottom - base * 1.0), radius: width * 0.17));
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(left - width, bottom - width * 2, left + width * 2, bottom));
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}

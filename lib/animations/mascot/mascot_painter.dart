import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'mascot_timeline.dart';

/// Paints the extruded "b" mascot and its coin at time [time] (seconds).
///
/// Geometry is expressed in the 100×120 unit space of [MascotTimeline] and
/// scaled so that the mascot is [mascotHeight] logical pixels tall, standing
/// on a ground line at [groundFraction] of the canvas height.
class MascotPainter extends CustomPainter {
  MascotPainter({
    required this.time,
    required this.mascotHeight,
    this.groundFraction = 0.84,
    this.crowned = false,
  }) : super(repaint: time);

  final ValueListenable<double> time;
  final double mascotHeight;
  final double groundFraction;

  /// Premium: a gold crown on the bowl, painted in body space so it rides
  /// every squash, stretch and lean (photo IMG_2402).
  final bool crowned;

  static final Path _front = _buildFront();
  static const _extrude = Offset(-7, -1.6);

  static Path _buildFront() {
    // Proportions from 7652/7664: short thick stem, large bowl.
    final stem = Path()
      ..addRRect(
        RRect.fromLTRBAndCorners(
          14,
          14,
          46,
          112,
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: const Radius.circular(20),
        ),
      );
    final bowl = Path()
      ..addOval(Rect.fromCircle(center: const Offset(60, 78), radius: 42));
    return Path.combine(PathOperation.union, stem, bowl);
  }

  TextPainter? _dollar;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final s = mascotHeight / MascotTimeline.unitHeight;
    final groundY = size.height * groundFraction;
    final cx = size.width / 2;

    // Fall distance: the feet start just above the top edge of the scene, so
    // the bottom of the b peeks in after ~0.1 s (7647).
    final drop = (groundY + size.height * 0.15) * MascotTimeline.fallHeight(t);

    _paintShadow(canvas, Offset(cx, groundY), s, t);

    // Body, scaled around the ground contact point. In the idle loop it
    // leans a little toward the coin lying on its right.
    final scale = MascotTimeline.bodyScale(t);
    final lean = MascotTimeline.idleLean(t);
    canvas.save();
    canvas.translate(cx + 2.5 * s * lean, groundY - drop);
    canvas.rotate(MascotTimeline.bodyRotation(t) + 0.09 * lean);
    canvas.scale(s * scale.dx, s * scale.dy);
    canvas.translate(-MascotTimeline.anchor.dx, -MascotTimeline.anchor.dy);
    _paintBody(canvas);
    _paintFace(canvas, t, lean);
    if (crowned) _paintCrown(canvas);
    canvas.restore();

    if (MascotTimeline.coinVisible(t)) {
      canvas.save();
      canvas.translate(cx, groundY);
      canvas.scale(s);
      canvas.translate(-MascotTimeline.anchor.dx, -MascotTimeline.anchor.dy);
      _paintCoin(canvas, t);
      canvas.restore();
    }
  }

  void _paintShadow(Canvas canvas, Offset ground, double s, double t) {
    final sh = MascotTimeline.shadow(t);
    final w = 78 * s * sh.dx;
    final paint = Paint()
      ..color = AppColors.groundShadow.withValues(
        alpha: AppColors.groundShadow.a * sh.dy,
      )
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 * s);
    canvas.drawOval(
      Rect.fromCenter(
        center: ground.translate(2 * s, 0),
        width: w,
        height: 6.5 * s,
      ),
      paint,
    );
  }

  void _paintBody(Canvas canvas) {
    // Solid extrusion: sweep the silhouette along the depth vector.
    final side = Paint()..color = AppColors.mascotSide;
    const steps = 10;
    for (var i = steps; i >= 1; i--) {
      final k = i / steps;
      if (i == steps) side.color = AppColors.mascotSideDark;
      canvas.drawPath(_front.shift(_extrude * k), side);
      side.color = AppColors.mascotSide;
    }

    final bounds = _front.getBounds();
    final front = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.8, -1),
        end: Alignment(0.7, 1),
        colors: [AppColors.mascotFrontLight, AppColors.mascotFront],
      ).createShader(bounds);
    canvas.drawPath(_front, front);

    // Subtle rim light on the front edge.
    canvas.drawPath(
      _front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: 0.25),
    );
  }

  void _paintFace(Canvas canvas, double t, double lean) {
    final lid = MascotTimeline.lid(t);
    final gaze = MascotTimeline.gazeDown(t);
    _paintEye(canvas, const Offset(49, 76), lid, gaze, left: true, side: lean);
    _paintEye(canvas, const Offset(73, 76), lid, gaze, left: false, side: lean);

    // Frown.
    final mouth = Path()
      ..moveTo(54, 99)
      ..quadraticBezierTo(61, 90.5, 68, 99);
    canvas.drawPath(
      mouth,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round
        ..color = AppColors.mascotInk,
    );
  }

  void _paintEye(
    Canvas canvas,
    Offset c,
    double lid,
    double gaze, {
    required bool left,
    double side = 0,
  }) {
    const w = 18.0, h = 15.0;
    final eyeRect = Rect.fromCenter(center: c, width: w, height: h);
    final ink = Paint()
      ..color = AppColors.mascotInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    if (lid >= 0.98) {
      // Closed: lid line + lower lash line ("= =" in 7650).
      final y = c.dy + 0.5;
      canvas.drawLine(
        Offset(c.dx - w / 2 + 0.5, y - 1.6),
        Offset(c.dx + w / 2 - 0.5, y - 1.6),
        ink,
      );
      canvas.drawLine(
        Offset(c.dx - w / 2 + 2, y + 1.8),
        Offset(c.dx + w / 2 - 2, y + 1.8),
        ink..strokeWidth = 1.2,
      );
      return;
    }

    final eye = Path()..addOval(eyeRect);
    canvas.drawPath(eye, Paint()..color = AppColors.mascotEyeWhite);

    canvas.save();
    canvas.clipPath(eye);
    // Pupil, low in the eye (gloomy look), drifting down toward the coin.
    // Pupil, low in the eye (gloomy look), drifting toward the coin.
    final pupil = Offset(
      c.dx + (left ? 0.3 : -0.3) + 2.2 * side,
      c.dy + 2.2 + 1.2 * gaze + 0.6 * side,
    );
    canvas.drawCircle(pupil, 3.5, Paint()..color = AppColors.mascotInk);
    canvas.drawCircle(
      pupil.translate(-0.9, -1),
      0.8,
      Paint()..color = Colors.white,
    );

    // Upper lid, slanted downward toward the outer corner (sad/annoyed).
    final edgeY = eyeRect.top + h * lid;
    const tilt = 1.6;
    final outer = left ? eyeRect.left : eyeRect.right;
    final inner = left ? eyeRect.right : eyeRect.left;
    final lidPath = Path()
      ..moveTo(outer - (left ? 2 : -2), eyeRect.top - 4)
      ..lineTo(inner + (left ? 2 : -2), eyeRect.top - 4)
      ..lineTo(inner + (left ? 2 : -2), edgeY - tilt)
      ..lineTo(outer - (left ? 2 : -2), edgeY + tilt)
      ..close();
    canvas.drawPath(lidPath, Paint()..color = AppColors.mascotLid);
    canvas.drawLine(
      Offset(outer, edgeY + tilt),
      Offset(inner, edgeY - tilt),
      ink,
    );
    canvas.restore();

    canvas.drawPath(
      eye,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = AppColors.mascotInk.withValues(alpha: 0.55),
    );
  }

  void _paintCoin(Canvas canvas, double t) {
    final pos = MascotTimeline.coinPosition(t);
    final facing = MascotTimeline.coinFacing(t);
    final lying = MascotTimeline.coinLying(t);
    const r = MascotTimeline.coinRadius;

    final fx = math.max(facing.abs(), 0.14);
    final sy = 1 - 0.42 * lying;

    canvas.save();
    canvas.translate(pos.dx, pos.dy + r * 0.42 * lying);
    canvas.rotate(MascotTimeline.coinRotation(t));
    canvas.scale(1, sy);

    // Edge thickness, visible when the coin turns.
    final edgeShift = (1 - fx) * 2.4 + 1.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(edgeShift, 0),
        width: 2 * r * fx,
        height: 2 * r,
      ),
      Paint()..color = AppColors.coinRim,
    );
    canvas.drawRect(
      Rect.fromLTRB(0, -r, edgeShift, r),
      Paint()..color = AppColors.coinRim,
    );
    final faceRect = Rect.fromCenter(
      center: Offset.zero,
      width: 2 * r * fx,
      height: 2 * r,
    );
    canvas.drawOval(
      faceRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.4),
          colors: [AppColors.coinLight, AppColors.coin],
        ).createShader(faceRect),
    );

    // Idle glint: a slanted light band sweeping across the face.
    final shine = MascotTimeline.coinShine(t);
    if (shine != null) {
      canvas.save();
      canvas.clipPath(Path()..addOval(faceRect));
      canvas.translate(-1.8 * r + 3.6 * r * shine, 0);
      canvas.skew(-0.5, 0);
      canvas.drawRect(
        Rect.fromLTRB(-r * 0.3, -r * 1.2, r * 0.3, r * 1.2),
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.9 * math.sin(math.pi * shine),
          ),
      );
      canvas.restore();
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 2 * r * fx * 0.72,
        height: 2 * r * 0.72,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = AppColors.coinRim.withValues(alpha: 0.7),
    );

    if (fx > 0.35) {
      final dollar = _dollar ??= TextPainter(
        text: const TextSpan(
          text: r'$',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
            color: AppColors.coinRim,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.scale(fx, 1);
      dollar.paint(canvas, Offset(-dollar.width / 2, -dollar.height / 2));
      canvas.restore();
    }
    canvas.restore();

    final sparkle = MascotTimeline.coinSparkle(t);
    if (sparkle > 0)
      _paintSparkle(canvas, pos.translate(r * 0.75, -r * 0.2), sparkle);
  }

  /// Four-point star with a soft glow.
  void _paintSparkle(Canvas canvas, Offset c, double k) {
    final len = 10 * k, w = 1.8 * k;
    final star = Path()
      ..moveTo(c.dx, c.dy - len)
      ..quadraticBezierTo(c.dx + w, c.dy - w, c.dx + len, c.dy)
      ..quadraticBezierTo(c.dx + w, c.dy + w, c.dx, c.dy + len)
      ..quadraticBezierTo(c.dx - w, c.dy + w, c.dx - len, c.dy)
      ..quadraticBezierTo(c.dx - w, c.dy - w, c.dx, c.dy - len)
      ..close();
    canvas.drawCircle(
      c,
      len * 0.6,
      Paint()
        ..color = AppColors.coinLight.withValues(alpha: 0.55 * k)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    canvas.drawPath(star, Paint()..color = Colors.white.withValues(alpha: k));
  }

  void _paintCrown(Canvas canvas) {
    // Sits tilted on the top-right of the bowl (bowl centre 60,78, radius 42).
    canvas.save();
    canvas.translate(70, 38);
    canvas.rotate(0.28);
    final crown = Path()
      ..moveTo(-15, 0)
      ..lineTo(-17, -15)
      ..lineTo(-8, -7)
      ..lineTo(0, -19)
      ..lineTo(8, -7)
      ..lineTo(17, -15)
      ..lineTo(15, 0)
      ..close();
    canvas.drawPath(
      crown.shift(const Offset(-2, 1)),
      Paint()..color = AppColors.coinRim,
    );
    canvas.drawPath(crown, Paint()..color = AppColors.coin);
    canvas.drawRect(
      const Rect.fromLTRB(-15, -4, 15, 0),
      Paint()..color = AppColors.coinRim,
    );
    for (final x in const [-9.0, 0.0, 9.0]) {
      canvas.drawCircle(
        Offset(x, -2),
        1.8,
        Paint()..color = const Color(0xFFE0307A),
      );
    }
    for (final tip in const [
      Offset(-17, -15),
      Offset(0, -19),
      Offset(17, -15),
    ]) {
      canvas.drawCircle(tip, 2.2, Paint()..color = AppColors.coinLight);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MascotPainter old) =>
      old.mascotHeight != mascotHeight ||
      old.groundFraction != groundFraction ||
      old.time != time ||
      old.crowned != crowned;
}

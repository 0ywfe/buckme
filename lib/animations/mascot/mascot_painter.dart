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

    if (!crowned && MascotTimeline.coinVisible(t)) {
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
    if (crowned) {
      _paintRichFace(canvas, t);
      return;
    }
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

  // Premium look, from the in-game Premium home (gold crown with a red centre
  // gem and blue side gems, smug half-closed eyes, cigar with smoke).
  static const _crownGold = Color(0xFFEDCF52);
  static const _crownShade = Color(0xFFC79A22);
  static const _gemRed = Color(0xFFD8323C);
  static const _gemBlue = Color(0xFF4FB6E8);
  static const _cigar = Color(0xFFA25C28);
  static const _cigarDark = Color(0xFF7A4219);
  static const _cigarBand = Color(0xFF8E2C2C);

  void _paintRichFace(Canvas canvas, double t) {
    // Half-closed, level lids: the look of someone who no longer checks prices.
    for (final c in const [Offset(47, 72), Offset(73, 72)]) {
      final eye = Rect.fromCenter(center: c, width: 22, height: 15);
      canvas.drawOval(eye, Paint()..color = AppColors.mascotEyeWhite);
      canvas.save();
      canvas.clipPath(Path()..addOval(eye));
      canvas.drawCircle(
        c.translate(2.5, 3),
        4.2,
        Paint()..color = AppColors.mascotInk,
      );
      canvas.drawRect(
        Rect.fromLTRB(eye.left - 1, eye.top - 1, eye.right + 1, c.dy - 2.5),
        Paint()..color = AppColors.mascotLid,
      );
      canvas.restore();
      canvas.drawLine(
        Offset(eye.left - 0.5, c.dy - 2.2),
        Offset(eye.right + 0.5, c.dy - 3.2),
        Paint()
          ..color = AppColors.mascotInk
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Puckered lips round the cigar.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(59, 93), width: 12, height: 10),
      Paint()..color = AppColors.mascotSideDark,
    );

    // Cigar, pointing out to the right and slightly up.
    canvas.save();
    canvas.translate(62, 92.5);
    canvas.rotate(-0.06);
    final body = RRect.fromLTRBR(0, -4.5, 40, 4.5, const Radius.circular(4));
    canvas.drawRRect(body, Paint()..color = _cigar);
    canvas.drawRect(
      const Rect.fromLTRB(1, 1.8, 37, 4.5),
      Paint()..color = _cigarDark,
    );
    canvas.drawRect(
      const Rect.fromLTRB(5, -4.5, 10, 4.5),
      Paint()..color = _cigarBand,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(35, -4.5, 42, 4.5, const Radius.circular(3)),
      Paint()..color = const Color(0xFFB9B4AE),
    );
    canvas.drawCircle(
      const Offset(42, 0),
      2.2,
      Paint()..color = const Color(0xFFE8E4DE),
    );
    canvas.restore();

    // Smoke curling up from the tip, drifting with time.
    final drift = math.sin(t * 2.2) * 1.6;
    final smoke = Path()
      ..moveTo(103, 86)
      ..cubicTo(99 + drift, 78, 108 + drift, 70, 103 + drift, 60)
      ..cubicTo(99 + drift, 52, 106, 46, 104 + drift, 36);
    canvas.drawPath(
      smoke,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x88A9A39B),
    );
  }

  void _paintCrown(Canvas canvas) {
    // Sits on the top of the bowl, right of the stem, tipped a little right.
    canvas.save();
    canvas.translate(70, 37);
    canvas.rotate(0.1);
    canvas.scale(1.3);
    final crown = Path()
      ..moveTo(-19, 0)
      ..lineTo(-21, -17)
      ..lineTo(-10, -8)
      ..lineTo(0, -21)
      ..lineTo(10, -8)
      ..lineTo(21, -17)
      ..lineTo(19, 0)
      ..close();
    canvas.drawPath(
      crown.shift(const Offset(-1.5, 1.5)),
      Paint()..color = _crownShade,
    );
    canvas.drawPath(crown, Paint()..color = _crownGold);
    canvas.drawRRect(
      RRect.fromLTRBR(-19.5, -5, 19.5, 1, const Radius.circular(1.5)),
      Paint()..color = _crownShade,
    );
    for (final tip in const [
      Offset(-21, -17),
      Offset(0, -21),
      Offset(21, -17),
    ]) {
      canvas.drawCircle(tip, 2.6, Paint()..color = _crownGold);
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, -14)
        ..lineTo(3.4, -9)
        ..lineTo(0, -4)
        ..lineTo(-3.4, -9)
        ..close(),
      Paint()..color = _gemRed,
    );
    for (final x in const [-12.0, 12.0]) {
      canvas.drawCircle(Offset(x, -7), 2.4, Paint()..color = _gemBlue);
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

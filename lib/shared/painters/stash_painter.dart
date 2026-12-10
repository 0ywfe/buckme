import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Premium Family Savings backdrop: bundles of cash and stacks of coins
/// around the mascot on a warm beige box (photos IMG_2402, IMG_2404).
class StashPainter extends CustomPainter {
  const StashPainter();

  static const background = Color(0xFFF2E6C9);
  static const _cash = Color(0xFF5DBB52);
  static const _cashDark = Color(0xFF3E8F3A);
  static const _band = Color(0xFFEAF6D8);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final ground = h * 0.85;
    final u = h / 100; // layout unit

    // Cash bundles, back row first.
    for (final b in const [
      (-0.20, -30.0, -0.10),
      (0.20, -32.0, 0.12),
      (-0.27, -14.0, 0.05),
      (0.27, -16.0, -0.06),
    ]) {
      _bundle(canvas, Offset(w / 2 + b.$1 * w, ground + b.$2 * u), u, b.$3);
    }
    // Coin stacks along the ground.
    for (final c in const [
      (-0.32, 5),
      (-0.24, 3),
      (0.24, 4),
      (0.32, 6),
      (0.18, 2),
    ]) {
      _coinStack(canvas, Offset(w / 2 + c.$1 * w, ground), u, c.$2);
    }
  }

  void _bundle(Canvas canvas, Offset centre, double u, double angle) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(angle);
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 26 * u, height: 13 * u),
      Radius.circular(1.5 * u),
    );
    canvas.drawRRect(body.shift(Offset(0, 2 * u)), Paint()..color = _cashDark);
    canvas.drawRRect(body, Paint()..color = _cash);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 5 * u, height: 13 * u),
      Paint()..color = _band,
    );
    canvas.restore();
  }

  void _coinStack(Canvas canvas, Offset base, double u, int count) {
    final rx = 5.5 * u, ry = 2.2 * u, step = 2.4 * u;
    for (var i = 0; i < count; i++) {
      final c = base.translate(0, -i * step);
      final rect = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
      canvas.drawRect(
        Rect.fromLTRB(rect.left, c.dy, rect.right, c.dy + step),
        Paint()..color = AppColors.coinRim,
      );
      canvas.drawOval(
        rect.shift(Offset(0, step)),
        Paint()..color = AppColors.coinRim,
      );
      canvas.drawOval(rect, Paint()..color = AppColors.coin);
    }
  }

  @override
  bool shouldRepaint(StashPainter oldDelegate) => false;
}

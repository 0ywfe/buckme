import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Premium Family Savings backdrop, from the in-game Premium home: a wall of
/// banknote bricks behind the mascot, gold coin stacks either side, a loose
/// note on the floor and a sparkle, on a cream box. Colours are sampled from
/// the game frame and white-balanced against the card white beside it.
class StashPainter extends CustomPainter {
  const StashPainter();

  static const background = Color(0xFFF6ECC2);
  static const _note = Color(0xFF7DD45C);
  static const _noteEdge = Color(0xFF3F9C3B);
  static const _noteMark = Color(0xFFCFF3BD);
  static const _coin = Color(0xFFEBAD3B);
  static const _coinRim = Color(0xFFC4831C);
  static const _coinShine = Color(0xFFFBD69D);
  static const _shadow = Color(0x22574870);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final ground = h * 0.85;
    final u = h / 100; // layout unit: 1% of the box height
    final cx = w / 2;

    // Dense pile of banknote bricks hugging the mascot, back rows first
    // (rows and offsets in box-height %, read off the game frame).
    const rows = [
      (-52.0, [-6.0, 12.0]),
      (-44.0, [-18.0, 2.0, 20.0]),
      (-36.0, [-26.0, -8.0, 10.0, 26.0]),
      (-28.0, [-30.0, -14.0, 14.0, 30.0]),
      (-20.0, [-34.0, -18.0, 18.0, 34.0]),
      (-12.0, [-32.0, -16.0, 16.0, 32.0]),
    ];
    for (final row in rows) {
      for (final dx in row.$2) {
        _brick(canvas, Offset(cx + dx * u, ground + row.$1 * u), u);
      }
    }
    // A note flying off the top.
    canvas.save();
    canvas.translate(cx - 14 * u, ground - 64 * u);
    canvas.rotate(-0.6);
    _note1(canvas, u, 14, 6);
    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, ground + u),
        width: 70 * u,
        height: 7 * u,
      ),
      Paint()..color = _shadow,
    );

    // Coin stacks: two left, two right, plus loose coins.
    for (final s in const [(-30.0, 7), (-20.0, 5), (24.0, 8), (32.0, 4)]) {
      _coinStack(canvas, Offset(cx + s.$1 * u, ground), u, s.$2);
    }
    _coinStack(canvas, Offset(cx - 12 * u, ground + 4 * u), u, 1);
    _coinStack(canvas, Offset(cx + 37 * u, ground + 3 * u), u, 1);

    // A loose note on the floor, tipped.
    canvas.save();
    canvas.translate(cx + 12 * u, ground + 3 * u);
    canvas.rotate(-0.18);
    _note1(canvas, u, 18, 6);
    canvas.restore();

    _sparkle(canvas, Offset(cx - 36 * u, ground - 26 * u), 3.2 * u);
  }

  void _brick(Canvas canvas, Offset c, double u) {
    final r = Rect.fromCenter(center: c, width: 17 * u, height: 8.5 * u);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r.shift(Offset(0, 1.4 * u)),
        Radius.circular(1.2 * u),
      ),
      Paint()..color = _noteEdge,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(1.2 * u)),
      Paint()..color = _note,
    );
    // Stacked-edge stripes and the face oval of the top note.
    final stripe = Paint()
      ..color = _noteEdge
      ..strokeWidth = 0.7 * u;
    for (var i = 1; i <= 2; i++) {
      final y = r.bottom - i * 2.2 * u;
      canvas.drawLine(Offset(r.left + u, y), Offset(r.right - u, y), stripe);
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(0, -1.6 * u),
        width: 5 * u,
        height: 3 * u,
      ),
      Paint()..color = _noteMark,
    );
  }

  void _note1(Canvas canvas, double u, double wu, double hu) {
    final r = Rect.fromCenter(
      center: Offset.zero,
      width: wu * u,
      height: hu * u,
    );
    canvas.drawRect(r.shift(Offset(0, 0.8 * u)), Paint()..color = _noteEdge);
    canvas.drawRect(r, Paint()..color = _note);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 4.5 * u, height: 3 * u),
      Paint()..color = _noteMark,
    );
  }

  void _coinStack(Canvas canvas, Offset base, double u, int count) {
    final rx = 5.4 * u, ry = 2.2 * u, step = 2.4 * u;
    for (var i = 0; i < count; i++) {
      final c = base.translate(0, -i * step);
      final top = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
      canvas.drawRect(
        Rect.fromLTRB(top.left, c.dy, top.right, c.dy + step),
        Paint()..color = _coinRim,
      );
      canvas.drawOval(top.shift(Offset(0, step)), Paint()..color = _coinRim);
      canvas.drawOval(top, Paint()..color = _coin);
      if (i == count - 1) {
        canvas.drawOval(
          Rect.fromCenter(
            center: c.translate(-1.2 * u, -0.4 * u),
            width: rx,
            height: ry * 0.7,
          ),
          Paint()..color = _coinShine,
        );
      }
    }
  }

  void _sparkle(Canvas canvas, Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final rr = i.isEven ? r : r * 0.28;
      final pt = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(p..close(), Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(StashPainter oldDelegate) => false;
}

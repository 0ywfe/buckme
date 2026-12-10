import 'package:buckme/animations/mascot/mascot_painter.dart';
import 'package:buckme/shared/painters/stash_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders the Premium Family Savings box (stash + crowned mascot at rest) for
/// side-by-side comparison with the in-game Premium home.
///
/// Regenerate with: flutter test --update-goldens test/premium_box_test.dart
void main() {
  testWidgets('premium family savings box', (tester) async {
    const w = 680.0, h = 360.0; // same 1.89 : 1 aspect as the game box
    tester.view.physicalSize = const Size(w, h);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: ColoredBox(
            color: StashPainter.background,
            child: CustomPaint(
              painter: const StashPainter(),
              foregroundPainter: MascotPainter(
                time: ValueNotifier(3.0), // settled, inside the idle loop
                mascotHeight: h * 0.6,
                groundFraction: 0.85,
                crowned: true,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/premium_box.png'),
    );
  });
}

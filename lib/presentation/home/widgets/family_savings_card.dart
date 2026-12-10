import 'package:flutter/material.dart';

import '../../../animations/mascot/mascot_scene.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_format.dart';
import '../../../data/models/models.dart';
import '../../../shared/painters/line_icons.dart';
import '../../../shared/painters/stash_painter.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/pressable.dart';
import '../../../shared/widgets/surfaces.dart';

/// "Conto per famiglie" card with the mascot drop animation (7646 → 7664).
class FamilySavingsCard extends StatelessWidget {
  const FamilySavingsCard({
    super.key,
    required this.account,
    required this.playToken,
    required this.onTap,
    this.premium = false,
  });

  final bool premium;
  final FamilySavingsAccount? account;
  final int playToken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = account;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Family Savings',
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusInner),
              child: AspectRatio(
                aspectRatio: 1 / 0.53,
                child: ColoredBox(
                  color: premium
                      ? StashPainter.background
                      : AppColors.illustrationGray,
                  child: CustomPaint(
                    painter: premium ? const StashPainter() : null,
                    child: LayoutBuilder(
                      builder: (context, c) => MascotScene(
                        mascotHeight: c.maxHeight * 0.6,
                        groundFraction: 0.85,
                        playToken: playToken,
                        delay: const Duration(milliseconds: 250),
                        crowned: premium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              a == null ? '' : MoneyFormat.amount(a.balance),
              style: AppTypography.amount,
            ),
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: 0.7,
              child: GoalProgressBar(value: a?.progress ?? 0),
            ),
            const SizedBox(height: 9),
            Text(
              a == null
                  ? ''
                  : a.goalReached
                  ? 'Goal ${MoneyFormat.compact(a.goal)}'
                  : '${MoneyFormat.amount(a.missingToGoal)} to next goal',
              style: AppTypography.bodySecondary,
            ),
            const SizedBox(height: 8),
            const OutlinePill(
              label: 'Family Savings',
              icon: LineIcon(LineIconType.piggy, size: 21),
            ),
          ],
        ),
      ),
    );
  }
}

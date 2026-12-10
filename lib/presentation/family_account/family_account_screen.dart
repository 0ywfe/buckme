import 'package:flutter/material.dart';

import '../../animations/mascot/mascot_scene.dart';
import '../../app/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/bars.dart';
import '../../shared/widgets/buttons.dart';

/// Conto per famiglie (7790, 7838): mascot, level summary, actions.
class FamilyAccountScreen extends StatefulWidget {
  const FamilyAccountScreen({super.key});

  @override
  State<FamilyAccountScreen> createState() => _FamilyAccountScreenState();
}

class _FamilyAccountScreenState extends State<FamilyAccountScreen>
    with RouteAware {
  int _mascotPlay = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => setState(() => _mascotPlay++);

  @override
  Widget build(BuildContext context) {
    final accounts = AppScope.of(context).accounts;
    return Scaffold(
      body: Column(
        children: [
          const AppNavBar(title: 'Family Savings'),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.familyBackgroundTop,
                    AppColors.familyBackgroundBottom,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.only(bottom: 160),
                    children: [
                      SizedBox(
                        height: 160,
                        child: MascotScene(
                          mascotHeight: 118,
                          groundFraction: 0.89,
                          playToken: _mascotPlay,
                          delay: const Duration(milliseconds: 280),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: ListenableBuilder(
                          listenable: accounts,
                          builder: (context, _) => accounts.family == null
                              ? const SizedBox.shrink()
                              : _LevelSummary(account: accounts.family!),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ActionSheet(
                      children: [
                        AppButton.primary(
                          label: 'Buck Yourself',
                          onTap: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.transfer),
                        ),
                        AppButton(
                          label: 'View Transactions',
                          onTap: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.transactions),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelSummary extends StatelessWidget {
  const _LevelSummary({required this.account});

  final FamilySavingsAccount account;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
        child: Column(
          children: [
            Text(
              MoneyFormat.amount(account.balance),
              style: AppTypography.amount.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 10),
            OutlinePill(
              label: account.currentLevel.name,
              centered: true,
              height: 34,
              borderColor: AppColors.levelPillBorder,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < account.levels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  _LevelBadge(unlocked: account.levels[i].unlocked),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Text(
              account.goalReached
                  ? 'Available goal reached!'
                  : '${MoneyFormat.amount(account.missingToGoal)} to next goal',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.unlocked});

  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: unlocked ? AppColors.primary : Colors.transparent,
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Icon(
        unlocked ? Icons.check_rounded : Icons.lock_outline_rounded,
        size: unlocked ? 19 : 15,
        color: unlocked ? Colors.white : AppColors.primary,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/models.dart';
import '../../services/maps_service.dart';
import '../../shared/widgets/balance_card.dart';
import '../../shared/widgets/bars.dart';
import '../../shared/widgets/surfaces.dart';
import '../goal/goal_editor_sheet.dart';
import 'widgets/atm_card.dart';
import 'widgets/faq_tile.dart';
import 'widgets/family_savings_card.dart';

/// Home (photos 7646 → 7696): fixed header, scrolling cards, FAQ.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  /// Incremented when Home becomes visible again → the mascot replays (7767).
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

  /// Popups (goal sheet) are routes too: closing them must not replay.
  bool _popupOpen = false;

  @override
  void didPopNext() {
    if (_popupOpen) {
      _popupOpen = false;
      return;
    }
    setState(() => _mascotPlay++);
  }

  Future<void> _editGoal() async {
    _popupOpen = true;
    await GoalEditorSheet.show(context);
  }

  Future<void> _openMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await MapsService.openAtmSearch()) {
      messenger.showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Couldn\'t open Google Maps'),
        ),
      );
    }
  }

  void _openFaq(FaqItem item) {
    if (item.kind == FaqKind.video) {
      Navigator.of(context).pushNamed(AppRoutes.video);
    } else {
      Navigator.of(context).pushNamed(AppRoutes.faq, arguments: item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final accounts = deps.accounts;
    final content = deps.content;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightOverlay,
      child: Scaffold(
        body: Column(
          children: [
            ListenableBuilder(
              listenable: accounts,
              builder: (context, _) => HomeHeader(
                members: accounts.members,
                onAvatarsTap: _editGoal,
                tierLabel: accounts.tier == AccountTier.premium
                    ? accounts.tier.label
                    : null,
                onLogoTap: () async {
                  await accounts.switchTier();
                  if (mounted) setState(() => _mascotPlay++);
                },
              ),
            ),
            Expanded(
              child: PatternBackground(
                child: Scrollbar(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([accounts, content]),
                    builder: (context, _) {
                      final current = accounts.current;
                      final family = accounts.family;
                      return ListView(
                        padding: EdgeInsets.fromLTRB(
                          AppDimens.screenPadding,
                          12,
                          AppDimens.screenPadding,
                          24 + MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          BalanceCard(
                            amount: current == null
                                ? ''
                                : MoneyFormat.amount(current.balance),
                            pillLabel: 'Checking Account',
                            premium: accounts.tier == AccountTier.premium,
                            onTap: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.currentAccount),
                          ),
                          const SizedBox(height: AppDimens.cardGap),
                          FamilySavingsCard(
                            account: family,
                            playToken: _mascotPlay,
                            premium: accounts.tier == AccountTier.premium,
                            onTap: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.familyAccount),
                          ),
                          if (accounts.perks.isNotEmpty) ...[
                            const SizedBox(height: AppDimens.cardGap),
                            FaqTile(
                              label: 'Perks',
                              onTap: () =>
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.perks),
                            ),
                          ],
                          const SizedBox(height: AppDimens.cardGap),
                          AtmCard(onSetDestination: () => _openMaps(context)),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                            child: Text(
                              'FAQs',
                              style: AppTypography.sectionLabel,
                            ),
                          ),
                          for (final item in content.faqs) ...[
                            FaqTile(
                              label: item.question,
                              onTap: () => _openFaq(item),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

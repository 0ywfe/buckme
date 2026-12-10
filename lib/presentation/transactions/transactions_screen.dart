import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/bars.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/surfaces.dart';

/// Transazioni (7814).
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = AppScope.of(context).accounts;
    return Scaffold(
      body: Column(
        children: [
          const AppNavBar(title: 'Transactions'),
          Expanded(
            child: PatternBackground(
              child: Scrollbar(
                child: ListenableBuilder(
                  listenable: accounts,
                  builder: (context, _) {
                    final items = accounts.transactions;
                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        AppDimens.screenPadding,
                        14,
                        AppDimens.screenPadding,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: items.length + 1,
                      separatorBuilder: (_, i) =>
                          SizedBox(height: i == 0 ? 10 : 12),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: Text(
                              'All',
                              style: AppTypography.bodySecondary,
                            ),
                          );
                        }
                        return _TransactionCard(transaction: items[i - 1]);
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final Transaction transaction;

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => UndefinedFlow.notify(context, 'Transaction detail'),
      borderRadius: BorderRadius.circular(_radius),
      child: AppCard(
        radius: _radius,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MemberAvatar(member: transaction.member, size: 27),
                const SizedBox(width: 9),
                Text(transaction.member.name, style: AppTypography.body),
              ],
            ),
            const SizedBox(height: 9),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.cardDivider,
            ),
            const SizedBox(height: 12),
            Text(
              MoneyFormat.amount(transaction.amount, signed: true),
              style: transaction.amount < 0
                  ? AppTypography.transactionAmount.copyWith(
                      color: AppColors.textPrimary,
                    )
                  : AppTypography.transactionAmount,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_format.dart';
import '../../shared/widgets/amount_field.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/sheets.dart';

/// Edit the family savings goal ("Obiettivo"), opened from the avatars in the
/// Home header. A goal above the current balance unlocks "Buckati 'sti soldi"
/// in Quantità.
class GoalEditorSheet extends StatefulWidget {
  const GoalEditorSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppSheet<void>(context, builder: (_) => const GoalEditorSheet());

  @override
  State<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<GoalEditorSheet> {
  late final TextEditingController _goal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final family = AppScope.of(context).accounts.family;
    _goal = TextEditingController(text: '${family?.goal ?? 0}');
  }

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = AmountField.valueOf(_goal);
    if (value <= 0) return;
    setState(() => _saving = true);
    await AppScope.of(context).accounts.updateFamilyGoal(value);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = AppScope.of(context).accounts;
    final family = accounts.family;
    final goal = AmountField.valueOf(_goal);
    final balance = family?.balance ?? 0;
    final reached = balance >= goal;

    return ActionSheet(
      children: [
        Row(
          children: [
            AvatarStack(members: accounts.members, size: 32),
            const SizedBox(width: 12),
            Expanded(child: Text('Family Goal', style: AppTypography.navTitle)),
          ],
        ),
        const SizedBox(height: 4),
        AmountField(
          controller: _goal,
          autofocus: true,
          height: 88,
          onChanged: (_) => setState(() {}),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            children: [
              Icon(
                reached
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reached
                      ? 'Goal already reached with ${MoneyFormat.amount(balance)}'
                      : '${MoneyFormat.amount(goal - balance)} to next goal',
                  style: AppTypography.bodySecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        AppButton.primary(
          label: 'Save Goal',
          loading: _saving,
          onTap: goal > 0 ? _save : null,
        ),
        AppButton(label: 'Cancel', onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}

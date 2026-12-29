import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// "Catat Tabungan" (attack) and "Catat Pengeluaran" (expense) buttons.
/// Both are disabled while a submission is in progress.
class TransactionActionButtons extends StatelessWidget {
  const TransactionActionButtons({
    super.key,
    required this.isSubmitting,
    required this.onSaving,
    required this.onExpense,
  });

  final bool isSubmitting;
  final VoidCallback onSaving;
  final VoidCallback onExpense;

  @override
  Widget build(BuildContext context) {
    final game = Theme.of(context).extension<GameColors>()!;

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: isSubmitting ? null : onSaving,
            style: FilledButton.styleFrom(
              backgroundColor: game.savingActionFill,
              foregroundColor: game.onSavingAction,
            ),
            icon: const Icon(Icons.savings_outlined, size: 18),
            label: const Text('Catat Tabungan', textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isSubmitting ? null : onExpense,
            style: OutlinedButton.styleFrom(
              foregroundColor: game.monsterHpText,
              side: BorderSide(color: game.monsterHpText, width: 1.5),
            ),
            icon: const Icon(Icons.receipt_long_outlined, size: 18),
            label: const Text('Catat Pengeluaran', textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}

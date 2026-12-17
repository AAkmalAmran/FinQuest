import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../utils/formatters.dart';

/// Live preview under the category chips: today's spend vs limit, or a
/// warning with the predicted HP loss when the typed amount would overspend.
class OveragePreviewBanner extends StatelessWidget {
  const OveragePreviewBanner({
    super.key,
    required this.category,
    required this.spentToday,
    required this.limit,
    required this.predictedHpLost,
  });

  final ExpenseCategory category;
  final int spentToday;
  final int limit;
  final int predictedHpLost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final isOver = predictedHpLost > 0;
    final foreground = isOver
        ? scheme.onErrorContainer
        : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isOver ? scheme.errorContainer : game.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isOver
                ? Icons.warning_amber_rounded
                : Icons.account_balance_wallet_outlined,
            size: 18,
            color: foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isOver
                  ? 'Melebihi batas! Jika dicatat sebagai pengeluaran, '
                        'Hero kehilangan $predictedHpLost HP.'
                  : 'Batas ${category.label} hari ini: '
                        '${formatRupiah(spentToday)} / ${formatRupiah(limit)}',
              style: tabularStyle(
                theme.textTheme.bodySmall?.copyWith(color: foreground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

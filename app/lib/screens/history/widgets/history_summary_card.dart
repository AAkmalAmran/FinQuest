import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class HistorySummaryCard extends StatelessWidget {
  const HistorySummaryCard({
    super.key,
    required this.totalSaving,
    required this.totalExpense,
  });

  final int totalSaving;
  final int totalExpense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Tabungan',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(totalSaving),
                  style: tabularStyle(
                    theme.textTheme.titleMedium?.copyWith(
                      color: game.heroHpText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: game.outlineSubtle,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Pengeluaran',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(totalExpense),
                  style: tabularStyle(
                    theme.textTheme.titleMedium?.copyWith(
                      color: game.monsterHpText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

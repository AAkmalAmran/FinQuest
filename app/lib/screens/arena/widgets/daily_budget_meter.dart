import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../utils/formatters.dart';

/// Today's spend vs daily limit for the selected category, including the
/// amount being typed. Status is icon + Indonesian text: "Aman",
/// "Hampir Habis" (>= 80%), or "Lewat Batas".
class DailyBudgetMeter extends StatelessWidget {
  const DailyBudgetMeter({
    super.key,
    required this.category,
    required this.spentToday,
    required this.limit,
    required this.pendingAmount,
  });

  final ExpenseCategory category;
  final int spentToday;
  final int limit;
  final int pendingAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final after = spentToday + pendingAmount;
    final ratio = limit <= 0 ? 1.0 : after / limit;
    final spentRatio = limit <= 0 ? 1.0 : (spentToday / limit).clamp(0.0, 1.0);

    final (IconData icon, String status, Color fg) = ratio > 1
        ? (Icons.warning_amber_rounded, 'Lewat Batas', game.monsterHpText)
        : ratio >= 0.8
        ? (Icons.hourglass_bottom_rounded, 'Hampir Habis', game.buffBadgeText)
        : (Icons.check_circle_outline, 'Aman', game.heroHpText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(category.icon, size: 16, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Batas hari ini',
                style: theme.textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 4),
            Text(
              status,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 10,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: game.progressTrack)),
                // Projected spend including the amount being typed.
                FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: ColoredBox(color: fg.withValues(alpha: 0.35)),
                ),
                FractionallySizedBox(
                  widthFactor: spentRatio,
                  heightFactor: 1,
                  child: ColoredBox(color: fg),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          pendingAmount <= 0
              ? '${formatRupiah(spentToday)} dari ${formatRupiah(limit)} terpakai'
              : spentToday > 0
              ? '${formatRupiah(spentToday)} + ${formatRupiah(pendingAmount)} '
                    'dari ${formatRupiah(limit)}'
              : '${formatRupiah(pendingAmount)} dari ${formatRupiah(limit)} '
                    'setelah dicatat',
          style: tabularStyle(theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}

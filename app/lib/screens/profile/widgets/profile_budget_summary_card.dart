import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../providers/game_rules.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class ProfileBudgetSummaryCard extends StatelessWidget {
  const ProfileBudgetSummaryCard({
    super.key,
    required this.budgets,
    required this.todaySpent,
    required this.totalSaving,
    required this.totalExpense,
    required this.onEditBudgets,
  });

  final List<Budget> budgets;
  final Map<ExpenseCategory, int> todaySpent;
  final int totalSaving;
  final int totalExpense;
  final VoidCallback onEditBudgets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final healthLabel = GameRules.financialHealthLabel(
      totalSaving,
      totalExpense,
    );
    final healthRatio = GameRules.financialHealthRatio(
      totalSaving,
      totalExpense,
    );
    final (healthBg, healthFg, healthIcon) = switch (healthLabel) {
      'Sehat' => (
          scheme.primaryContainer,
          game.heroHpText,
          Icons.verified_outlined,
        ),
      'Waspada' => (
          game.buffBadgeFill,
          game.buffBadgeText,
          Icons.warning_amber_rounded,
        ),
      _ => (
          scheme.errorContainer,
          game.monsterHpText,
          Icons.trending_down_rounded,
        ),
    };

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text('Anggaran Harian', style: theme.textTheme.titleMedium),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  StatPillBadge(
                    label: healthLabel,
                    icon: healthIcon,
                    backgroundColor: healthBg,
                    foregroundColor: healthFg,
                    compact: true,
                  ),
                  TextButton(
                    onPressed: onEditBudgets,
                    child: const Text('Atur Batas'),
                  ),
                ],
              ),
            ],
          ),
          Text(
            'Rasio Tabungan: ${(healthRatio * 100).round()}% • ${formatRupiah(totalSaving)} ditabung',
            style: tabularStyle(theme.textTheme.bodySmall),
          ),
          const SizedBox(height: 12),
          ...ExpenseCategory.values.map((category) {
            final budget = budgets.firstWhere(
              (b) => b.category == category,
              orElse: () => Budget(
                category: category,
                dailyLimit: category.defaultLimit,
              ),
            );
            final spent = todaySpent[category] ?? 0;
            final ratio = budget.dailyLimit <= 0
                ? 0.0
                : (spent / budget.dailyLimit).clamp(0.0, 1.0);
            final isOver = spent > budget.dailyLimit;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 2,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            category.icon,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category.label,
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOver) ...[
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 14,
                              color: game.monsterHpText,
                            ),
                            const SizedBox(width: 2),
                          ],
                          Text(
                            '${formatRupiah(spent)} / ${formatRupiah(budget.dailyLimit)}',
                            style: tabularStyle(
                              theme.textTheme.bodySmall?.copyWith(
                                color: isOver
                                    ? game.monsterHpText
                                    : scheme.onSurfaceVariant,
                                fontWeight: isOver
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 8,
                      color: game.progressTrack,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: ratio,
                          heightFactor: 1,
                          child: ColoredBox(
                            color: isOver ? game.monsterHpFill : scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

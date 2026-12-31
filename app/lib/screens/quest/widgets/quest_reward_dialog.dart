import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../widgets/soft_card.dart';
import 'quest_chest_info.dart';

/// Celebrates a completed quest step, or an opened daily chest.
Future<void> showQuestRewardDialog(
  BuildContext context, {
  required ArticleClaimResult result,
  required int stepsUntilChest,
}) {
  if (result.chestTier != null) {
    HapticFeedback.heavyImpact();
  } else {
    HapticFeedback.lightImpact();
  }
  return showDialog<void>(
    context: context,
    builder: (_) => QuestRewardDialog(
      result: result,
      stepsUntilChest: stepsUntilChest,
    ),
  );
}

class QuestRewardDialog extends StatelessWidget {
  const QuestRewardDialog({
    super.key,
    required this.result,
    required this.stepsUntilChest,
  });

  final ArticleClaimResult result;
  final int stepsUntilChest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final chest = result.chestTier;
    final heroColors = chest == null
        ? (fill: scheme.primaryContainer, text: scheme.onPrimaryContainer)
        : chestTierColors(theme, chest);
    final notes = [
      if (result.streakBonusGold > 0)
        'Bonus streak ${result.streakDays} hari: +${result.streakBonusGold} Gold',
      if (result.leveledUp) 'Naik ke Level ${result.newLevel}!',
      if (result.buffAdded == 0) 'Buff ATK sudah penuh, diganti Gold.',
      if (chest != null)
        'Misi hari ini tuntas. Peti baru menunggu besok!'
      else
        '$stepsUntilChest misi lagi untuk membuka peti.',
    ];
    final pills = [
      if (result.buffAdded > 0)
        StatPillBadge(
          label: '+${result.buffAdded} ATK',
          icon: Icons.bolt,
          backgroundColor: game.buffBadgeFill,
          foregroundColor: game.buffBadgeText,
        ),
      if (result.goldEarned > 0)
        StatPillBadge(
          label: '+${result.goldEarned} Gold',
          icon: Icons.monetization_on_outlined,
          backgroundColor: game.goldBadgeFill,
          foregroundColor: game.goldBadgeText,
        ),
      StatPillBadge(
        label: '+${result.expEarned} XP',
        icon: Icons.star_rounded,
        backgroundColor: game.xpBadgeFill,
        foregroundColor: game.xpBadgeText,
      ),
    ];

    return AlertDialog(
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PopIn(
            order: 0,
            child: CircleAvatar(
              radius: 44,
              backgroundColor: heroColors.fill,
              child: Icon(
                chest == null ? Icons.auto_awesome : Icons.inventory_2_rounded,
                size: 48,
                color: heroColors.text,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            chest == null ? 'Misi Selesai!' : '${chest.label} Terbuka!',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, pill) in pills.indexed)
                _PopIn(order: index + 1, child: pill),
            ],
          ),
          for (final note in notes) ...[
            const SizedBox(height: 10),
            Text(
              note,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Mantap!'),
        ),
      ],
    );
  }
}

/// Scales its child in; later [order] values finish later for a staggered look.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = order * 0.15;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Interval(start, start + 0.5, curve: Curves.easeOutBack),
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}

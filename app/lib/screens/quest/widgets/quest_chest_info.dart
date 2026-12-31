import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../utils/formatters.dart';

/// Badge colors for a chest tier; always shown together with the tier label.
({Color fill, Color text}) chestTierColors(ThemeData theme, ChestTier tier) {
  final game = theme.extension<GameColors>()!;
  return switch (tier) {
    ChestTier.common => (
        fill: game.surfaceInput,
        text: theme.colorScheme.onSurfaceVariant,
      ),
    ChestTier.rare => (fill: game.xpBadgeFill, text: game.xpBadgeText),
    ChestTier.epic => (fill: game.goldBadgeFill, text: game.goldBadgeText),
  };
}

/// Opens a sheet that discloses every chest tier with its chance and content.
Future<void> showQuestChestInfo(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _QuestChestInfoSheet(),
  );
}

class _QuestChestInfoSheet extends StatelessWidget {
  const _QuestChestInfoSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Peti Harta Harian', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Selesaikan 3 misi (artikel atau game) dalam sehari untuk membuka satu peti. '
              'Setiap peti pasti berisi hadiah.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            for (final tier in ChestTier.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: chestTierColors(theme, tier).fill,
                  child: Icon(
                    Icons.inventory_2_rounded,
                    color: chestTierColors(theme, tier).text,
                  ),
                ),
                title: Text(tier.label, style: theme.textTheme.titleSmall),
                subtitle: Text('+${tier.gold} Gold • +${tier.exp} XP'),
                trailing: Text(
                  '${tier.chancePercent}%',
                  style: tabularStyle(theme.textTheme.titleMedium),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Peti hanya didapat dari misi harian, tidak bisa dibeli.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

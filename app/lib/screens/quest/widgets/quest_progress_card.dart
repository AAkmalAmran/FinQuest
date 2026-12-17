import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

/// Displays daily financial literacy quest progress and active attack buff.
class QuestProgressCard extends StatelessWidget {
  const QuestProgressCard({
    super.key,
    required this.claimsToday,
    required this.attackBuff,
  });

  final int claimsToday;
  final int attackBuff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: scheme.primary,
                child: Icon(
                  Icons.menu_book_rounded,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quest Harian: Literasi Finansial',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$claimsToday/${GameRules.maxQuestClaimsPerDay} diklaim hari ini • Maks +${GameRules.maxAttackBuff} ATK',
                      style: tabularStyle(theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatPillBadge(
                label: '+$attackBuff ATK',
                icon: Icons.bolt,
                backgroundColor: game.buffBadgeFill,
                foregroundColor: game.buffBadgeText,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              GameRules.maxQuestClaimsPerDay,
              (index) {
                final filled = index < claimsToday;
                return Expanded(
                  child: Container(
                    height: 8,
                    margin: EdgeInsets.only(
                      right: index < GameRules.maxQuestClaimsPerDay - 1 ? 8 : 0,
                    ),
                    decoration: BoxDecoration(
                      color: filled ? scheme.primary : game.progressTrack,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

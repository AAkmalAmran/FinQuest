import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';
import 'quest_chest_info.dart';
import 'quest_chest_path.dart';

/// Daily reading quest progress, shown as a path leading to the treasure chest.
class QuestProgressCard extends StatelessWidget {
  const QuestProgressCard({
    super.key,
    required this.claimsToday,
    required this.attackBuff,
  });

  final int claimsToday;
  final int attackBuff;

  String get _hint {
    final remaining = GameRules.maxQuestClaimsPerDay - claimsToday;
    if (remaining <= 0) return 'Peti hari ini sudah dibuka. Kembali besok!';
    if (remaining == 1) return 'Tinggal 1 misi lagi untuk membuka peti!';
    return 'Selesaikan $remaining misi lagi untuk membuka peti.';
  }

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
          QuestChestPath(
            claimsToday: claimsToday,
            onChestTap: () => showQuestChestInfo(context),
          ),
          const SizedBox(height: 8),
          Text(
            _hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

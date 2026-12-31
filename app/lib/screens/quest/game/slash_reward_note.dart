import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/soft_card.dart';

/// Short summary of what the next round pays, or why it pays nothing.
class SlashRewardNote extends StatelessWidget {
  const SlashRewardNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final hasReward =
        context.select<GameStore, bool>((s) => s.canEarnSlashReward);
    final attackBuff =
        context.select<GameStore, int>((s) => s.gameState.attackBuff);
    final buffGain = GameRules.questBuffGain(attackBuff);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasReward ? 'Hadiah hari ini' : 'Hadiah hari ini sudah selesai',
            style: theme.textTheme.titleSmall,
          ),
          if (hasReward) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatPillBadge(
                  label: '${SlashRank.c.gold}-${SlashRank.s.gold} Gold',
                  icon: Icons.monetization_on_outlined,
                  backgroundColor: game.goldBadgeFill,
                  foregroundColor: game.goldBadgeText,
                ),
                StatPillBadge(
                  label: buffGain > 0
                      ? '+$buffGain ATK'
                      : '+${GameRules.questFullBuffGold} Gold (ATK penuh)',
                  icon: Icons.bolt,
                  backgroundColor: game.buffBadgeFill,
                  foregroundColor: game.buffBadgeText,
                ),
                StatPillBadge(
                  label: '+${GameRules.questExpPerArticle} XP',
                  icon: Icons.star,
                  backgroundColor: game.xpBadgeFill,
                  foregroundColor: game.xpBadgeText,
                ),
                StatPillBadge(
                  label: '1 langkah peti',
                  icon: Icons.inventory_2,
                  backgroundColor: game.goldBadgeFill,
                  foregroundColor: game.goldBadgeText,
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Text(
            hasReward
                ? 'Sekali sehari, minimal ${GameRules.slashMinCorrectForReward} '
                    'jawaban benar. Makin tinggi peringkat, makin banyak Gold.'
                : 'Ronde ini hanya untuk skor dan peringkat. '
                    'Hadiah tersedia lagi besok.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

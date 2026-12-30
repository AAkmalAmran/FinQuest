import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../models/monster.dart';
import '../../../widgets/soft_card.dart';
import 'monster_hp_section.dart';
import 'monster_stage_visual.dart';

class MonsterBattleCard extends StatelessWidget {
  const MonsterBattleCard({
    super.key,
    required this.state,
    required this.monster,
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
  });

  final GameState state;
  final Monster monster;
  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final expTarget = state.level * 100;

    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              StatPillBadge(
                label: '• Lv. ${state.level}',
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                compact: true,
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  StatPillBadge(
                    label: 'HP ${state.hp}/${state.maxHp}',
                    icon: Icons.favorite,
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: game.monsterHpText,
                    compact: true,
                  ),
                  StatPillBadge(
                    label: '${state.exp}/$expTarget XP',
                    icon: Icons.star_rounded,
                    backgroundColor: game.buffBadgeFill,
                    foregroundColor: game.buffBadgeText,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.isAdventureComplete)
            AdventureCompletedBanner(
              onSwitchMonster: onSwitchMonster,
              onRestartAdventure: onRestartAdventure,
            )
          else ...[
            MonsterStageVisual(
              monster: monster,
              onSwitchMonster: onSwitchMonster,
              feedbackText: feedbackText,
              feedbackIsPositive: feedbackIsPositive,
              shakeTick: shakeTick,
            ),
            Text(
              monster.name,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              monster.description,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            MonsterHpSection(monster: monster),
          ],
        ],
      ),
    );
  }
}

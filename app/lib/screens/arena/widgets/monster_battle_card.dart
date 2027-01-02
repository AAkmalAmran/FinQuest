import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../models/monster.dart';
import '../../../widgets/soft_card.dart';
import 'hero_battle_hud.dart';
import 'monster_hp_section.dart';
import 'monster_journey_strip.dart';
import 'monster_stage_visual.dart';

/// Battle card: hero HUD, a "VS" divider, adventure journey strip, monster
/// stage, and monster HP. Shows [AdventureCompletedBanner] after the last
/// monster is defeated.
class MonsterBattleCard extends StatelessWidget {
  const MonsterBattleCard({
    super.key,
    required this.state,
    required this.monster,
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    this.monsters = const [],
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
  });

  final GameState state;
  final Monster monster;
  final List<Monster> monsters;
  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroBattleHud(state: state),
          const SizedBox(height: 14),
          const _VersusDivider(),
          const SizedBox(height: 12),
          if (state.isAdventureComplete)
            AdventureCompletedBanner(
              onSwitchMonster: onSwitchMonster,
              onRestartAdventure: onRestartAdventure,
            )
          else ...[
            if (monsters.isNotEmpty) ...[
              MonsterJourneyStrip(monsters: monsters, activeId: monster.id),
              const SizedBox(height: 8),
            ],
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
            MonsterHpSection(
              monster: monster,
              attackBuff: state.attackBuff,
              equipmentBonusAtk: state.equipmentBonusAtk,
            ),
          ],
        ],
      ),
    );
  }
}

class _VersusDivider extends StatelessWidget {
  const _VersusDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    return Row(
      children: [
        Expanded(child: Divider(color: game.outlineSubtle)),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: game.damageBadgeFill,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'VS',
            style: theme.textTheme.labelSmall?.copyWith(
              color: game.onDamageBadge,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Expanded(child: Divider(color: game.outlineSubtle)),
      ],
    );
  }
}

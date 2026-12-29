import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';
import 'adventure_complete_card.dart';
import 'monster_journey_strip.dart';
import 'monster_stage.dart';

/// Monster Boros card: adventure journey strip, name, description, "Ganti"
/// pill, dark stage and HP bar.
/// Switches to [AdventureCompleteCard] after the last monster is defeated.
class MonsterBattleCard extends StatelessWidget {
  const MonsterBattleCard({
    super.key,
    required this.monster,
    required this.isAdventureComplete,
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
    this.monsters = const [],
  });

  final Monster monster;
  final bool isAdventureComplete;
  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  /// All monsters in adventure order; shows the journey strip when not empty.
  final List<Monster> monsters;

  @override
  Widget build(BuildContext context) {
    if (isAdventureComplete) {
      return AdventureCompleteCard(
        onSwitchMonster: onSwitchMonster,
        onRestartAdventure: onRestartAdventure,
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (monsters.isNotEmpty) ...[
            MonsterJourneyStrip(monsters: monsters, activeId: monster.id),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monster.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: game.monsterHpText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(monster.description, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Visual pill is 34 dp tall; the padded tap target keeps 48 dp.
              OutlinedButton(
                onPressed: onSwitchMonster,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 34),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: const StadiumBorder(),
                  side: BorderSide(color: game.outlineSubtle, width: 1.5),
                ),
                child: Text(
                  'Ganti',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MonsterStage(
            monster: monster,
            feedbackText: feedbackText,
            feedbackIsPositive: feedbackIsPositive,
            shakeTick: shakeTick,
          ),
          const SizedBox(height: 12),
          HpBar(
            label: 'HP Monster Boros',
            icon: Icons.pest_control_outlined,
            current: monster.currentHp,
            max: monster.maxHp,
            fillColor: game.monsterHpFill,
            labelColor: game.monsterHpText,
          ),
        ],
      ),
    );
  }
}

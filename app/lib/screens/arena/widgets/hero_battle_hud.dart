import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';

/// Hero side of the battle card: level badge, green HP bar with a
/// "Kritis" warning, EXP progress to the next level, and combat stat chips
/// (equipment ATK, shield %, pending quest buff).
class HeroBattleHud extends StatelessWidget {
  const HeroBattleHud({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final hasBuff = state.attackBuff > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StatPillBadge(
              label: 'Lv. ${state.level}',
              icon: Icons.military_tech_outlined,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              compact: true,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.heroName,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        HpBar(
          label: 'HP Pahlawan',
          icon: Icons.favorite_rounded,
          current: state.hp,
          max: state.maxHp,
          fillColor: game.heroHpFill,
          labelColor: game.heroHpText,
          criticalThreshold: 0.25,
        ),
        const SizedBox(height: 10),
        HpBar(
          label: 'EXP ke Lv. ${state.level + 1}',
          icon: Icons.star_rounded,
          current: state.expIntoLevel,
          max: 100,
          unit: 'XP',
          height: 8,
          fillColor: game.xpBadgeText,
          labelColor: game.xpBadgeText,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            StatPillBadge(
              label: '+${state.equipmentBonusAtk} ATK',
              icon: Icons.gavel_rounded,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              compact: true,
            ),
            StatPillBadge(
              label: 'Tameng ${state.shieldPercent}%',
              icon: Icons.shield_outlined,
              backgroundColor: game.xpBadgeFill,
              foregroundColor: game.xpBadgeText,
              compact: true,
            ),
            StatPillBadge(
              label: hasBuff ? '+${state.attackBuff} Buff' : 'Tanpa Buff',
              icon: Icons.bolt,
              backgroundColor: hasBuff ? game.buffBadgeFill : game.surfaceInput,
              foregroundColor: hasBuff
                  ? game.buffBadgeText
                  : scheme.onSurfaceVariant,
              compact: true,
            ),
          ],
        ),
      ],
    );
  }
}

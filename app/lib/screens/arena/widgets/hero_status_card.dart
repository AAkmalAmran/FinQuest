import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../widgets/hero_avatar.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';

class HeroStatusCard extends StatelessWidget {
  const HeroStatusCard({
    super.key,
    required this.state,
  });

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HeroAvatar(
                equippedArmorId: state.equippedArmor,
                equippedHeadgearId: state.equippedHeadgear,
                equippedWeaponId: state.equippedWeapon,
                size: 52,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.heroName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Level ${state.level} Pahlawan',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                alignment: WrapAlignment.end,
                children: [
                  StatPillBadge(
                    label: '\$ ${state.gold}',
                    backgroundColor: game.goldBadgeFill,
                    foregroundColor: game.goldBadgeText,
                    compact: true,
                  ),
                  StatPillBadge(
                    label: '${state.exp} XP',
                    backgroundColor: game.xpBadgeFill,
                    foregroundColor: game.xpBadgeText,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          HpBar(
            label: 'HP Hero',
            current: state.hp,
            max: state.maxHp,
            fillColor: game.heroHpFill,
            labelColor: game.heroHpText,
          ),
        ],
      ),
    );
  }
}

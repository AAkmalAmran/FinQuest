import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../widgets/hero_avatar.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';
import 'hero_stat_chips.dart';

/// Arena hero card: layered avatar with level badge, Gold, HP (with critical
/// warning), EXP progress to the next level, and combat stat chips.
class HeroStatusCard extends StatelessWidget {
  const HeroStatusCard({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    HeroAvatar(
                      equippedArmorId: state.equippedArmor,
                      equippedHeadgearId: state.equippedHeadgear,
                      equippedWeaponId: state.equippedWeapon,
                      size: 52,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: _LevelBadge(level: state.level),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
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
                      'Level ${state.level} Pahlawan Hemat',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatPillBadge(
                label: '${state.gold} Gold',
                icon: Icons.monetization_on_outlined,
                backgroundColor: game.goldBadgeFill,
                foregroundColor: game.goldBadgeText,
              ),
            ],
          ),
          const SizedBox(height: 14),
          HpBar(
            label: 'HP Hero',
            icon: Icons.favorite_rounded,
            current: state.hp,
            max: state.maxHp,
            fillColor: game.heroHpFill,
            labelColor: game.heroHpText,
            criticalThreshold: 0.25,
          ),
          const SizedBox(height: 10),
          HpBar(
            label: 'EXP menuju Level ${state.level + 1}',
            icon: Icons.auto_awesome,
            current: state.expIntoLevel,
            max: 100,
            unit: 'XP',
            height: 8,
            fillColor: game.xpBadgeText,
            labelColor: game.xpBadgeText,
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 12),
          HeroStatChips(state: state),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: game.surfaceCard, width: 2),
      ),
      child: Text(
        'Lv $level',
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

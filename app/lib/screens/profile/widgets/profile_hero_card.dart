import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/hero_avatar.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';

class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.state,
    required this.isUpdatingName,
    required this.onEditName,
  });

  final GameState state;
  final bool isUpdatingName;
  final VoidCallback onEditName;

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
                size: 64,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            state.heroName,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          onPressed: isUpdatingName ? null : onEditName,
                          icon: isUpdatingName
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.edit_outlined, size: 18),
                          tooltip: 'Ubah Nama',
                        ),
                      ],
                    ),
                    Text(
                      'Level ${state.level} • Finansial Warrior',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _HeroStatColumn(
                  icon: Icons.monetization_on_outlined,
                  bgColor: game.goldBadgeFill,
                  fgColor: game.goldBadgeText,
                  value: '${state.gold}',
                  label: 'Koin Emas',
                ),
              ),
              Expanded(
                child: _HeroStatColumn(
                  icon: Icons.bolt,
                  bgColor: game.buffBadgeFill,
                  fgColor: game.buffBadgeText,
                  value: '+${state.equipmentBonusAtk}',
                  label: 'Bonus ATK',
                ),
              ),
              Expanded(
                child: _HeroStatColumn(
                  icon: Icons.shield_outlined,
                  bgColor: game.xpBadgeFill,
                  fgColor: game.xpBadgeText,
                  value: '${state.shieldPercent}%',
                  label: 'Proteksi Tameng',
                ),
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
          const SizedBox(height: 4),
          Text(
            'Total EXP: ${state.exp} XP',
            style: tabularStyle(theme.textTheme.bodySmall),
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}

class _HeroStatColumn extends StatelessWidget {
  const _HeroStatColumn({
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: bgColor,
          child: Icon(icon, size: 18, color: fgColor),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: tabularStyle(
            theme.textTheme.titleSmall?.copyWith(color: fgColor),
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

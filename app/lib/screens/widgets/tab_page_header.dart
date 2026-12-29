import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/game_state.dart';
import '../../widgets/hero_avatar.dart';
import '../../widgets/soft_card.dart';

class TabPageHeader extends StatelessWidget {
  const TabPageHeader({
    required this.title,
    required this.state,
    super.key,
  });

  final String title;
  final GameState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${state.heroName}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: theme.textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatPillBadge(
          label: '${state.gold}',
          icon: Icons.monetization_on_outlined,
          backgroundColor: game.goldBadgeFill,
          foregroundColor: game.goldBadgeText,
          compact: true,
        ),
        const SizedBox(width: 8),
        HeroAvatar(
          equippedArmorId: state.equippedArmor,
          equippedHeadgearId: state.equippedHeadgear,
          equippedWeaponId: state.equippedWeapon,
          size: 46,
        ),
      ],
    );
  }
}

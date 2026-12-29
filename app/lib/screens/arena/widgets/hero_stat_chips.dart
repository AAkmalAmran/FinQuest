import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../widgets/soft_card.dart';

/// Compact combat stats under the hero bars: total ATK bonus, shield %, and
/// the pending quest buff. Each chip pairs an icon with text (never color only).
class HeroStatChips extends StatelessWidget {
  const HeroStatChips({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        StatPillBadge(
          label: '+${state.equipmentBonusAtk} ATK Perlengkapan',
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
          label: state.attackBuff > 0
              ? '+${state.attackBuff} Buff Quest'
              : 'Belum ada Buff Quest',
          icon: Icons.bolt,
          backgroundColor: state.attackBuff > 0
              ? game.buffBadgeFill
              : game.surfaceInput,
          foregroundColor: state.attackBuff > 0
              ? game.buffBadgeText
              : scheme.onSurfaceVariant,
          compact: true,
        ),
      ],
    );
  }
}

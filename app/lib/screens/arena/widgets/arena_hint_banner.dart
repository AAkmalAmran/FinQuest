import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/soft_card.dart';

/// Lavender info banner above the transaction form, showing the active
/// quest attack buff when present.
class ArenaHintBanner extends StatelessWidget {
  const ArenaHintBanner({super.key, required this.attackBuff});

  final int attackBuff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, size: 20, color: scheme.onPrimaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Catat tabungan untuk menyerang Monster Boros!',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (attackBuff > 0) ...[
            const SizedBox(width: 8),
            StatPillBadge(
              label: '+$attackBuff Buff ATK',
              icon: Icons.bolt,
              backgroundColor: game.buffBadgeFill,
              foregroundColor: game.buffBadgeText,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}

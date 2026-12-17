import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/soft_card.dart';

/// End-of-adventure card shown after the last Monster Boros is defeated.
class AdventureCompleteCard extends StatelessWidget {
  const AdventureCompleteCard({
    super.key,
    required this.onSwitchMonster,
    required this.onRestartAdventure,
  });

  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: game.goldBadgeFill,
            child: Icon(
              Icons.emoji_events_outlined,
              size: 32,
              color: game.goldBadgeText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Semua Monster Boros Dikalahkan!',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Kamu telah menaklukkan seluruh Monster Boros. Mulai petualangan '
            'baru atau pilih monster untuk dilawan lagi.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onSwitchMonster,
                  child: const Text('Pilih Monster'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onRestartAdventure,
                  icon: const Icon(Icons.replay),
                  label: const Text(
                    'Mulai Petualangan Baru',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/soft_card.dart';
import '../game/slash_game_screen.dart';

/// Entry card that opens the Tebas Godaan mini-game.
class QuestGameCard extends StatelessWidget {
  const QuestGameCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final hasReward =
        context.select<GameStore, bool>((s) => s.canEarnSlashReward);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: game.monsterStageBg,
                child: Image.asset(slashMonsterAsset, width: 42, height: 42),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tebas Godaan', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      hasReward
                          ? 'Game 60 detik. Hadiah: 1 langkah peti dan 10-30 Gold.'
                          : 'Hadiah hari ini selesai. Main lagi untuk kejar skor!',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const SlashGameScreen()),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(hasReward ? 'Main Sekarang' : 'Main Lagi'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/slash_card.dart';
import '../../../widgets/soft_card.dart';
import 'slash_game_screen.dart';
import 'slash_reward_note.dart';

/// Story, controls, and start button shown before a round.
class SlashIntroView extends StatelessWidget {
  const SlashIntroView({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Image.asset(slashMonsterAsset, height: 140),
        const SizedBox(height: 12),
        Text(
          'Monster Belanja menyerang dompetmu!',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          slashScenario,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        SoftCard(
          child: Column(
            children: [
              _Rule(
                icon: Icons.swipe_left,
                color: game.monsterHpText,
                title: 'Geser kiri untuk menebas',
                body: 'Tolak keinginan dan lukai monster.',
              ),
              _Rule(
                icon: Icons.swipe_right,
                color: game.heroHpText,
                title: 'Geser kanan untuk membayar',
                body: 'Penuhi kebutuhan. Menebasnya melukai Hero!',
              ),
              _Rule(
                icon: Icons.local_fire_department,
                color: game.buffBadgeText,
                title: 'Jaga combo',
                body: '5 benar beruntun membuat seranganmu dua kali lipat.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SlashRewardNote(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onStart,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Mulai'),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall),
                Text(body, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

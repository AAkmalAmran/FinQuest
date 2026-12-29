import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';
import '../../../utils/formatters.dart';

class MonsterHpSection extends StatelessWidget {
  const MonsterHpSection({required this.monster, super.key});

  final Monster monster;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final ratio =
        monster.maxHp <= 0 ? 0.0 : (monster.currentHp / monster.maxHp).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: game.outlineSubtle),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.circle, size: 8, color: game.monsterHpFill),
            const SizedBox(width: 6),
            Expanded(child: Text('Monster HP', style: theme.textTheme.labelLarge)),
            Text('${monster.currentHp}', style: tabularStyle(theme.textTheme.labelLarge)),
            Text(' / ${monster.maxHp} HP', style: tabularStyle(theme.textTheme.bodySmall)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 10,
            color: game.progressTrack,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                tween: Tween<double>(begin: ratio, end: ratio),
                builder: (_, value, _) => FractionallySizedBox(
                  widthFactor: value,
                  heightFactor: 1,
                  child: ColoredBox(color: scheme.primary),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 2,
          children: [
            Text('Sisa HP: $percent%', style: tabularStyle(theme.textTheme.bodySmall)),
            Text(
              'Butuh ${formatRupiah(monster.currentHp * 1000)} lagi',
              style: tabularStyle(
                theme.textTheme.bodySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AdventureCompletedBanner extends StatelessWidget {
  const AdventureCompletedBanner({
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    super.key,
  });

  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: game.goldBadgeFill,
          child: Icon(Icons.emoji_events_outlined, size: 32, color: game.goldBadgeText),
        ),
        const SizedBox(height: 10),
        Text(
          'Semua Monster Boros Dikalahkan!',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Mulai petualangan baru atau pilih monster untuk dilawan lagi.',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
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
                label: const Text('Mulai Baru'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

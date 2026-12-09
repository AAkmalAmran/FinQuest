import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';

class MonsterBattleCard extends StatelessWidget {
  const MonsterBattleCard({
    super.key,
    required this.monster,
    required this.isAdventureComplete,
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
  });

  final Monster monster;
  final bool isAdventureComplete;
  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    if (isAdventureComplete) {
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
              'Kamu telah menaklukkan seluruh Monster Boros. Mulai petualangan baru atau pilih monster untuk dilawan lagi.',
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
                    label: const Text('Mulai Baru'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monster.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: game.monsterHpText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      monster.description,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onSwitchMonster,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 34),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: const StadiumBorder(),
                  side: BorderSide(color: game.outlineSubtle, width: 1.5),
                ),
                child: Text(
                  'Ganti',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 170,
            decoration: BoxDecoration(
              color: game.monsterStageBg,
              borderRadius: BorderRadius.circular(16),
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  scheme.primary.withValues(alpha: 0.30),
                  game.monsterStageBg,
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey(shakeTick),
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  tween: Tween<double>(begin: 1, end: 0),
                  builder: (context, value, child) {
                    final offsetX = value > 0
                        ? (value * 8 * ((value * 10).round().isEven ? 1 : -1))
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(offsetX, 0),
                      child: child,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Image.asset(
                      monster.assetImagePath,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, _, _) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pest_control_outlined,
                              size: 56,
                              color: game.monsterHpFill,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              monster.name,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: game.onMonsterStage,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (feedbackText != null)
                  Positioned(
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: feedbackIsPositive
                            ? game.buffBadgeFill
                            : game.monsterHpFill,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        feedbackText!,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: feedbackIsPositive
                              ? game.buffBadgeText
                              : game.onMonsterStage,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          HpBar(
            label: 'HP Monster Boros',
            current: monster.currentHp,
            max: monster.maxHp,
            fillColor: game.monsterHpFill,
            labelColor: game.monsterHpText,
          ),
        ],
      ),
    );
  }
}

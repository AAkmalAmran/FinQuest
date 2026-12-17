import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';

/// Dark rounded stage (`170 px`, `#141318`) rendering the monster sprite
/// with a shake animation and a floating battle feedback pill.
class MonsterStage extends StatelessWidget {
  const MonsterStage({
    super.key,
    required this.monster,
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
  });

  final Monster monster;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: game.monsterStageBg,
        borderRadius: BorderRadius.circular(16),
        gradient: RadialGradient(
          radius: 0.85,
          colors: [scheme.primary.withValues(alpha: 0.30), game.monsterStageBg],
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
                  ? value * 8 * ((value * 10).round().isEven ? 1 : -1)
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
                semanticLabel: monster.name,
                errorBuilder: (context, _, _) => _fallback(theme, game),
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
                      : game.damageBadgeFill,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  feedbackText!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: feedbackIsPositive
                        ? game.buffBadgeText
                        : game.onDamageBadge,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallback(ThemeData theme, GameColors game) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.pest_control_outlined, size: 56, color: game.monsterHpFill),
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
  }
}

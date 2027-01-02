import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';
import 'battle_feedback_pill.dart';

/// Monster sprite on a soft radial glow with a shake-on-hit animation, the
/// "Ganti" switch pill, and the floating battle feedback pill.
class MonsterStageVisual extends StatelessWidget {
  const MonsterStageVisual({
    required this.monster,
    required this.onSwitchMonster,
    this.feedbackText,
    this.feedbackIsPositive = true,
    this.shakeTick = 0,
    super.key,
  });

  final Monster monster;
  final VoidCallback onSwitchMonster;
  final String? feedbackText;
  final bool feedbackIsPositive;
  final int shakeTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 172,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  game.goldBadgeFill,
                  scheme.primaryContainer.withValues(alpha: 0.45),
                  game.surfaceCard.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            key: ValueKey<int>(shakeTick),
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
            child: Image.asset(
              monster.assetImagePath,
              width: 132,
              height: 132,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              semanticLabel: monster.name,
              errorBuilder: (_, _, _) => Icon(
                Icons.pest_control_outlined,
                size: 64,
                color: scheme.primary,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: OutlinedButton.icon(
              onPressed: onSwitchMonster,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: const StadiumBorder(),
                backgroundColor: game.surfaceCard,
                side: BorderSide(color: game.outlineSubtle),
              ),
              icon: Icon(Icons.swap_horiz, size: 16, color: scheme.primary),
              label: Text(
                'Ganti',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (feedbackText != null)
            Positioned(
              top: 4,
              child: BattleFeedbackPill(
                text: feedbackText!,
                isPositive: feedbackIsPositive,
                tick: shakeTick,
              ),
            ),
        ],
      ),
    );
  }
}

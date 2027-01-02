import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Floating "-N HP Monster" / "Hero -N HP" pill over the monster stage.
/// Pops in with a scale animation (skipped under reduce motion) and pairs an
/// icon with the text so the outcome is never conveyed by color alone.
class BattleFeedbackPill extends StatelessWidget {
  const BattleFeedbackPill({
    super.key,
    required this.text,
    required this.isPositive,
    required this.tick,
  });

  final String text;
  final bool isPositive;

  /// Changes on every new hit so the pop-in animation replays.
  final int tick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final fg = isPositive ? game.buffBadgeText : game.onDamageBadge;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(tick),
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      tween: Tween<double>(begin: 0.6, end: 1),
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: Opacity(opacity: scale.clamp(0.0, 1.0), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isPositive ? game.buffBadgeFill : game.damageBadgeFill,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPositive ? Icons.flash_on_rounded : Icons.heart_broken_outlined,
              size: 16,
              color: fg,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

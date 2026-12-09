import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../utils/formatters.dart';

class HpBar extends StatelessWidget {
  const HpBar({
    super.key,
    required this.label,
    required this.current,
    required this.max,
    required this.fillColor,
    this.labelColor,
    this.height = 10,
  });

  final String label;
  final int current;
  final int max;
  final Color fillColor;
  final Color? labelColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final ratio = max <= 0 ? 0.0 : (current / max).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: labelColor ?? theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$current / $max HP ($percent%)',
              style: tabularStyle(
                theme.textTheme.bodySmall?.copyWith(
                  color: labelColor ?? theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: height,
            color: game.progressTrack,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                tween: Tween<double>(begin: ratio, end: ratio),
                builder: (context, animatedRatio, _) {
                  return FractionallySizedBox(
                    widthFactor: animatedRatio,
                    heightFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

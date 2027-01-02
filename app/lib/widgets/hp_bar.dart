import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../utils/formatters.dart';

/// Rounded progress bar with a label row (`label` left, `current / max unit
/// (pct%)` right). Used for Hero HP, Monster HP and EXP.
///
/// When [criticalThreshold] is set and the ratio drops to or below it, a
/// warning icon + "Kritis" text is shown so status is never color-only.
class HpBar extends StatelessWidget {
  const HpBar({
    super.key,
    required this.label,
    required this.current,
    required this.max,
    required this.fillColor,
    this.labelColor,
    this.height = 10,
    this.icon,
    this.unit = 'HP',
    this.criticalThreshold,
  });

  final String label;
  final int current;
  final int max;
  final Color fillColor;
  final Color? labelColor;
  final double height;
  final IconData? icon;
  final String unit;
  final double? criticalThreshold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final ratio = max <= 0 ? 0.0 : (current / max).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final isCritical = criticalThreshold != null && ratio <= criticalThreshold!;
    final textColor = labelColor ?? theme.colorScheme.onSurfaceVariant;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: textColor,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      label: '$label $current dari $max $unit${isCritical ? ', kritis' : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: labelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCritical) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: textColor,
                      ),
                      const SizedBox(width: 2),
                      Text('Kritis', style: labelStyle),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$current / $max $unit ($percent%)',
                style: tabularStyle(
                  labelStyle?.copyWith(
                    color: labelColor ?? theme.colorScheme.onSurface,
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
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(end: ratio),
                builder: (context, animatedRatio, _) {
                  return FractionallySizedBox(
                    widthFactor: animatedRatio,
                    heightFactor: 1,
                    child: DecoratedBox(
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
        ],
      ),
    );
  }
}

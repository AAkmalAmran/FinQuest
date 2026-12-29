import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class OriginAwareMenuItem<T> {
  const OriginAwareMenuItem({required this.value, required this.label, required this.icon});

  final T value;
  final String label;
  final IconData icon;
}

Future<T?> showOriginAwareMenu<T>({
  required BuildContext context,
  required Rect anchorRect,
  required List<OriginAwareMenuItem<T>> items,
}) {
  return Navigator.of(context).push<T>(
    _OriginAwareMenuRoute<T>(anchorRect: anchorRect, items: items),
  );
}

class _OriginAwareMenuRoute<T> extends PopupRoute<T> {
  _OriginAwareMenuRoute({required this.anchorRect, required this.items});

  final Rect anchorRect;
  final List<OriginAwareMenuItem<T>> items;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Tutup menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 150);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    const double menuWidth = 196;
    const double margin = 16;
    const double gap = 8;

    final overlaySize = MediaQuery.sizeOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final estimatedHeight = 12 + (items.length * 48.0);
    final maxLeft = math.max(margin, overlaySize.width - menuWidth - margin);
    final left = (anchorRect.right - menuWidth).clamp(margin, maxLeft);
    final spaceBelow = overlaySize.height - anchorRect.bottom - gap - margin;
    final openUpward = spaceBelow < estimatedHeight && anchorRect.top - gap - margin >= estimatedHeight;
    final originX = (((anchorRect.center.dx - left) / menuWidth) * 2 - 1).clamp(-1.0, 1.0);
    final origin = Alignment(originX, openUpward ? 1.0 : -1.0);

    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final card = _OriginAwareMenuCard<T>(width: menuWidth, items: items);
    final animatedCard = disableAnimations
        ? card
        : AnimatedBuilder(
            animation: curved,
            child: card,
            builder: (context, child) {
              final value = curved.value;
              final dy = (1 - value) * (openUpward ? 6.0 : -6.0);
              return FadeTransition(
                opacity: curved,
                child: Transform.translate(
                  offset: Offset(0, dy),
                  child: Transform.scale(alignment: origin, scale: 0.88 + (0.12 * value), child: child),
                ),
              );
            },
          );

    return Stack(
      children: [
        Positioned(
          left: left,
          top: openUpward ? null : anchorRect.bottom + gap,
          bottom: openUpward ? overlaySize.height - anchorRect.top + gap : null,
          child: animatedCard,
        ),
      ],
    );
  }
}

class _OriginAwareMenuCard<T> extends StatelessWidget {
  const _OriginAwareMenuCard({required this.width, required this.items});

  final double width;
  final List<OriginAwareMenuItem<T>> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Container(
      width: width,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: game.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: game.outlineSubtle),
        boxShadow: [BoxShadow(color: game.cardShadow, blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).pop(item.value),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Icon(item.icon, size: 20, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

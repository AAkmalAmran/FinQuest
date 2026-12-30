import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({
    super.key,
    required this.child,
    required this.semanticsLabel,
  });

  final Widget child;
  final String semanticsLabel;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _curved = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (!disableAnimations && tickerEnabled) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: _SkeletonScope(
        animation: _curved,
        child: widget.child,
      ),
    );
  }
}

class _SkeletonScope extends InheritedNotifier<Animation<double>> {
  const _SkeletonScope({
    required Animation<double> animation,
    required super.child,
  }) : super(notifier: animation);

  static double progressOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_SkeletonScope>()
            ?.notifier
            ?.value ??
        0.5;
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
    this.isCircle = false,
  });

  final double? width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final game = Theme.of(context).extension<GameColors>()!;
    final t = _SkeletonScope.progressOf(context);
    final fill = Color.lerp(game.surfaceInput, game.outlineSubtle, t)!;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      ),
    );
  }
}

class TabHeaderSkeleton extends StatelessWidget {
  const TabHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 116, height: 13, borderRadius: 6),
              SizedBox(height: 6),
              SkeletonBox(width: 176, height: 22, borderRadius: 8),
            ],
          ),
        ),
        SizedBox(width: 8),
        SkeletonBox(width: 58, height: 26, borderRadius: 999),
        SizedBox(width: 6),
        SkeletonBox(width: 46, height: 46, isCircle: true),
      ],
    );
  }
}

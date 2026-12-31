import 'package:flutter/material.dart';

import '../../../models/slash_card.dart';
import 'slash_card_face.dart';

/// Plays once over the next card: splits a slashed card, or slides a paid one.
class SlashCardExit extends StatelessWidget {
  const SlashCardExit({
    super.key,
    required this.card,
    required this.isSlashed,
  });

  final SlashCard card;
  final bool isSlashed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          tween: Tween(begin: 0, end: 1),
          builder: (_, t, _) {
            if (t >= 1) return const SizedBox.shrink();
            return Opacity(
              opacity: 1 - t,
              child: isSlashed
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        _half(t, isTop: true),
                        _half(t, isTop: false),
                      ],
                    )
                  : Transform.translate(
                      offset: Offset(280 * t, 0),
                      child: _face(),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _half(double t, {required bool isTop}) {
    final direction = isTop ? -1.0 : 1.0;
    return Transform.translate(
      offset: Offset(50 * t * direction, 60 * t * direction),
      child: Transform.rotate(
        angle: 0.18 * t * direction,
        child: ClipPath(clipper: _HalfClipper(isTop: isTop), child: _face()),
      ),
    );
  }

  Widget _face() => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: SlashCardFace(card: card),
      );
}

class _HalfClipper extends CustomClipper<Path> {
  const _HalfClipper({required this.isTop});

  final bool isTop;

  @override
  Path getClip(Size size) {
    final edge = isTop ? 0.0 : size.height;
    return Path()
      ..moveTo(0, edge)
      ..lineTo(size.width, edge)
      ..lineTo(size.width, size.height * 0.35)
      ..lineTo(0, size.height * 0.65)
      ..close();
  }

  @override
  bool shouldReclip(_HalfClipper oldClipper) => oldClipper.isTop != isTop;
}

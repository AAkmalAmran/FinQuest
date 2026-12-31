import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/slash_card.dart';
import 'slash_card_exit.dart';
import 'slash_card_face.dart';

/// Swipeable card with equivalent buttons and a per-card time bar.
class SlashCardStage extends StatefulWidget {
  const SlashCardStage({
    super.key,
    required this.card,
    required this.timeLeft,
    required this.onDecide,
  });

  final SlashCard card;

  /// Remaining share of this card's time, from 1 to 0.
  final double timeLeft;

  /// Called with true to slash the card, or false to pay for it.
  final ValueChanged<bool> onDecide;

  @override
  State<SlashCardStage> createState() => _SlashCardStageState();
}

class _SlashCardStageState extends State<SlashCardStage> {
  static const double _threshold = 80;
  static const double _flingVelocity = 700;

  double _drag = 0;
  SlashCard? _draggedCard;
  SlashCard? _leavingCard;
  bool _leavingBySlash = false;

  @override
  void didUpdateWidget(SlashCardStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card != widget.card) _drag = 0;
  }

  void _decide(bool slash) {
    setState(() {
      _leavingCard = widget.card;
      _leavingBySlash = slash;
      _drag = 0;
      _draggedCard = null;
    });
    widget.onDecide(slash);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    // A drag that outlives its expired card must not move the next one.
    if (_draggedCard != widget.card) return;
    setState(() => _drag += details.primaryDelta ?? 0);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_draggedCard != widget.card) return;
    final velocity = details.primaryVelocity ?? 0;
    final isFling = velocity.abs() > _flingVelocity && velocity * _drag > 0;
    if (_drag.abs() >= _threshold || isFling) {
      _decide(_drag < 0);
    } else {
      setState(() => _drag = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final leaving = _leavingCard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: widget.timeLeft.clamp(0, 1),
          minHeight: 6,
          semanticsLabel: 'Sisa waktu kartu',
          borderRadius: BorderRadius.circular(999),
        ),
        const SizedBox(height: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onHorizontalDragStart: (_) => _draggedCard = widget.card,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              child: Transform.translate(
                offset: Offset(_drag, 0),
                child: Transform.rotate(
                  angle: _drag / 1200,
                  child: SlashCardFace(card: widget.card, drag: _drag),
                ),
              ),
            ),
            if (leaving != null && !MediaQuery.disableAnimationsOf(context))
              Positioned.fill(
                child: SlashCardExit(
                  key: ObjectKey(leaving),
                  card: leaving,
                  isSlashed: _leavingBySlash,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _decide(true),
                style: FilledButton.styleFrom(
                  backgroundColor: game.damageBadgeFill,
                  foregroundColor: game.onDamageBadge,
                ),
                icon: const Icon(Icons.content_cut),
                label: const Text('Tebas'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _decide(false),
                style: FilledButton.styleFrom(
                  backgroundColor: game.savingActionFill,
                  foregroundColor: game.onSavingAction,
                ),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Bayar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/slash_session.dart';
import '../../../widgets/hp_bar.dart';
import 'slash_game_screen.dart';

/// Dark stage with the monster, its HP bar, and popping hit feedback.
class SlashMonsterStage extends StatelessWidget {
  const SlashMonsterStage({
    super.key,
    required this.monsterHp,
    required this.feedback,
    required this.feedbackTick,
  });

  final int monsterHp;
  final SlashFeedback? feedback;
  final int feedbackTick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: game.monsterStageBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          HpBar(
            label: 'Monster',
            current: monsterHp,
            max: GameRules.slashMonsterHp,
            fillColor: game.monsterHpFill,
            labelColor: game.onMonsterStage,
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            key: ValueKey(feedbackTick),
            duration: duration,
            tween: Tween(begin: feedback == null ? 0 : 1, end: 0),
            builder: (_, value, child) => Transform.translate(
              offset: Offset(
                value * 10 * ((value * 10).round().isEven ? 1 : -1),
                0,
              ),
              child: child,
            ),
            child: Opacity(
              opacity: monsterHp == 0 ? 0.35 : 1,
              child: Image.asset(slashMonsterAsset, height: 96),
            ),
          ),
          const SizedBox(height: 6),
          if (feedback == null)
            Text(
              'Tebas keinginan, bayar kebutuhan!',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: game.onMonsterStage,
              ),
            )
          else
            TweenAnimationBuilder<double>(
              key: ValueKey('feedback-$feedbackTick'),
              duration: duration,
              curve: Curves.easeOutBack,
              tween: Tween(begin: 0.6, end: 1),
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: _FeedbackLabel(feedback: feedback!),
            ),
        ],
      ),
    );
  }
}

class _FeedbackLabel extends StatelessWidget {
  const _FeedbackLabel({required this.feedback});

  final SlashFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final color = game.onMonsterStage;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          feedback.isPositive ? Icons.bolt : Icons.heart_broken_outlined,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            feedback.text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

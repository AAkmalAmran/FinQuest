import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/slash_session.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/hp_bar.dart';
import '../../../widgets/soft_card.dart';
import 'slash_card_stage.dart';
import 'slash_monster_stage.dart';

/// Active round: timer, monster, hero HUD, and the swipeable card.
class SlashBattleView extends StatelessWidget {
  const SlashBattleView({
    super.key,
    required this.session,
    required this.feedback,
    required this.feedbackTick,
    required this.onDecide,
  });

  final SlashSession session;
  final SlashFeedback? feedback;
  final int feedbackTick;
  final ValueChanged<bool> onDecide;

  static const List<String> _phaseLabels = [
    'Babak 1: Pemanasan',
    'Babak 2: Godaan Licik',
    'Babak 3: Bos Mengamuk',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final hasBoost = GameRules.slashComboMultiplier(session.combo) > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _phaseLabels[session.phase],
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.timer_outlined, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              '${session.secondsLeft} dtk',
              style: tabularStyle(theme.textTheme.titleSmall),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SlashMonsterStage(
          monsterHp: session.monsterHp,
          feedback: feedback,
          feedbackTick: feedbackTick,
        ),
        const SizedBox(height: 10),
        HpBar(
          label: 'Hero',
          icon: Icons.favorite,
          current: session.heroHp,
          max: GameRules.slashHeroHp,
          fillColor: game.heroHpFill,
          labelColor: game.heroHpText,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 6,
          children: [
            StatPillBadge(
              label: formatRupiah(session.wallet),
              icon: Icons.account_balance_wallet_outlined,
              backgroundColor: game.goldBadgeFill,
              foregroundColor: game.goldBadgeText,
            ),
            StatPillBadge(
              label: 'Combo ${session.combo}${hasBoost ? " (x2)" : ""}',
              icon: Icons.local_fire_department,
              backgroundColor: hasBoost ? game.buffBadgeFill : game.surfaceInput,
              foregroundColor: hasBoost
                  ? game.buffBadgeText
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SlashCardStage(
          card: session.card!,
          timeLeft: 1 - session.cardElapsedMs / session.cardLimitMs,
          onDecide: onDecide,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../models/slash_card.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/slash_session.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';
import 'slash_monster_stage.dart';

/// Rank, near-miss message, and the traps that caught the player.
class SlashResultView extends StatelessWidget {
  const SlashResultView({
    super.key,
    required this.session,
    required this.onReplay,
  });

  final SlashSession session;
  final VoidCallback onReplay;

  String get _headline => switch (session.outcome!) {
        SlashOutcome.victory => 'Monster kalah!',
        SlashOutcome.timeUp => 'Waktu habis, kamu bertahan!',
        SlashOutcome.broke => 'Dompetmu habis!',
        SlashOutcome.exhausted => 'Hero kelelahan!',
      };

  String get _monsterStatus {
    final left = (session.monsterHp / GameRules.slashMonsterHp * 100).ceil();
    if (left == 0) return 'Monster tumbang!';
    return left <= 50
        ? 'Hampir menang! HP monster tinggal $left%.'
        : 'HP monster masih $left%.';
  }

  List<String> get _lessons {
    final lessons = <String>[];
    for (final trap in SlashTrap.values) {
      final count = session.paidWants.where((c) => c.trap == trap).length;
      if (count == 0) continue;
      lessons.add('$count kartu ${trap.label}. ${trap.lesson}');
    }
    if (session.slashedNeeds.isNotEmpty) {
      final names = session.slashedNeeds.map((c) => c.name).toSet().join(', ');
      lessons.add('Kebutuhan yang kamu tebas: $names.');
    }
    if (session.missed > 0) {
      lessons.add('${session.missed} kartu terlewat karena terlalu lama.');
    }
    return lessons;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final lessons = _lessons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: game.goldBadgeFill,
            child: Text(
              session.rank.label,
              semanticsLabel: 'Peringkat ${session.rank.label}',
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.displayMedium?.copyWith(
                color: game.goldBadgeText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _headline,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        SlashMonsterStage(
          monsterHp: session.monsterHp,
          feedback: (text: _monsterStatus, isPositive: session.monsterHp == 0),
          feedbackTick: 0,
        ),
        const SizedBox(height: 12),
        Text(
          'Skor ${session.score} • Combo terbaik ${session.bestCombo} • '
          '${session.correct} benar',
          textAlign: TextAlign.center,
          style: tabularStyle(theme.textTheme.titleSmall),
        ),
        if (session.correct < GameRules.slashMinCorrectForReward) ...[
          const SizedBox(height: 8),
          Text(
            'Minimal ${GameRules.slashMinCorrectForReward} jawaban benar untuk mendapat hadiah.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 16),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lessons.isEmpty ? 'Tanpa Jebakan!' : 'Jebakan yang Mengenaimu',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (lessons.isEmpty)
                Text(
                  'Semua pilihanmu tepat. Dompetmu aman!',
                  style: theme.textTheme.bodyMedium,
                ),
              for (final lesson in lessons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lightbulb_outline, size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(lesson, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onReplay,
          icon: const Icon(Icons.replay),
          label: const Text('Main Lagi'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kembali ke Quest'),
        ),
      ],
    );
  }
}

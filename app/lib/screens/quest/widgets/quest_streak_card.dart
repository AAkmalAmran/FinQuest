import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

/// Reading streak summary with a seven-day strip ending today.
class QuestStreakCard extends StatelessWidget {
  const QuestStreakCard({
    super.key,
    required this.streakDays,
    required this.claimDates,
  });

  final int streakDays;
  final Set<String> claimDates;

  static const List<String> _weekdays = [
    'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', //
  ];

  String _hint(bool claimedToday) {
    if (streakDays == 0) return 'Selesaikan 1 misi untuk memulai streak.';
    if (!claimedToday) return 'Selesaikan 1 misi hari ini agar streak berlanjut!';
    final milestone = GameRules.nextStreakMilestone(streakDays);
    final bonus = GameRules.streakBonusGold(milestone);
    return '${milestone - streakDays} hari lagi untuk bonus +$bonus Gold.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final now = DateTime.now();
    final days = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: game.buffBadgeFill,
                child: Icon(
                  Icons.local_fire_department,
                  color: game.buffBadgeText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Streak $streakDays hari',
                      style: tabularStyle(theme.textTheme.titleMedium),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _hint(claimDates.contains(dateKey(now))),
                      style: tabularStyle(theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: _DayMark(
                    label: _weekdays[day.weekday - 1],
                    isClaimed: claimDates.contains(dateKey(day)),
                    isToday: day == days.last,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({
    required this.label,
    required this.isClaimed,
    required this.isToday,
  });

  final String label;
  final bool isClaimed;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Semantics(
      label: '${isToday ? "Hari ini" : label}: '
          '${isClaimed ? "misi selesai" : "tanpa misi"}',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isClaimed ? game.buffBadgeFill : game.surfaceInput,
              border: isToday
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            child: isClaimed
                ? Icon(Icons.check, size: 16, color: game.buffBadgeText)
                : null,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

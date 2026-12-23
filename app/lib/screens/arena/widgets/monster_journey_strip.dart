import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';

/// Adventure progress across the 3 Monster Boros (`kopi` -> `belanja` ->
/// `sushi`): defeated (check), active (sword), upcoming (lock), plus a
/// "Monster N dari 3" label so progress is readable without color.
class MonsterJourneyStrip extends StatelessWidget {
  const MonsterJourneyStrip({
    super.key,
    required this.monsters,
    required this.activeId,
  });

  final List<Monster> monsters;
  final String activeId;

  @override
  Widget build(BuildContext context) {
    if (monsters.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final ordered = [...monsters]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final activeIndex = ordered.indexWhere((m) => m.id == activeId);

    return Row(
      children: [
        for (var i = 0; i < ordered.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: ordered[i - 1].isDefeated
                    ? theme.extension<GameColors>()!.heroHpFill
                    : theme.colorScheme.outlineVariant,
              ),
            ),
          _JourneyNode(monster: ordered[i], isActive: i == activeIndex),
        ],
        const SizedBox(width: 10),
        Text(
          'Monster ${activeIndex < 0 ? 1 : activeIndex + 1} dari ${ordered.length}',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _JourneyNode extends StatelessWidget {
  const _JourneyNode({required this.monster, required this.isActive});

  final Monster monster;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final game = Theme.of(context).extension<GameColors>()!;

    final (IconData icon, Color fill, Color fg, String status) = isActive
        ? (
            Icons.sports_martial_arts,
            scheme.primary,
            scheme.onPrimary,
            'sedang dilawan',
          )
        : monster.isDefeated
        ? (
            Icons.check_rounded,
            game.savingActionFill,
            game.onSavingAction,
            'sudah dikalahkan',
          )
        : (
            Icons.lock_outline,
            game.surfaceInput,
            scheme.onSurfaceVariant,
            'belum dilawan',
          );

    return Tooltip(
      message: '${monster.name} ($status)',
      child: Semantics(
        label: '${monster.name}, $status',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: isActive ? 30 : 24,
          height: isActive ? 30 : 24,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: Icon(icon, size: isActive ? 18 : 14, color: fg),
        ),
      ),
    );
  }
}

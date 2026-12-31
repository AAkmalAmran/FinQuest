import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/game_rules.dart';
import '../../../utils/formatters.dart';

/// Three reading steps connected to a tappable daily treasure chest.
class QuestChestPath extends StatelessWidget {
  const QuestChestPath({
    super.key,
    required this.claimsToday,
    required this.onChestTap,
  });

  final int claimsToday;
  final VoidCallback onChestTap;

  @override
  Widget build(BuildContext context) {
    final game = Theme.of(context).extension<GameColors>()!;
    final isOpened = claimsToday >= GameRules.maxQuestClaimsPerDay;

    return Row(
      children: [
        for (var i = 0; i < GameRules.maxQuestClaimsPerDay; i++) ...[
          _StepNode(number: i + 1, isDone: i < claimsToday),
          Expanded(child: _Connector(isDone: i < claimsToday)),
        ],
        IconButton(
          onPressed: onChestTap,
          tooltip: isOpened ? 'Peti sudah dibuka' : 'Lihat isi peti harta',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          style: IconButton.styleFrom(
            backgroundColor: game.goldBadgeFill,
            foregroundColor: game.goldBadgeText,
          ),
          icon: Icon(isOpened ? Icons.task_alt : Icons.inventory_2_rounded),
        ),
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({required this.number, required this.isDone});

  final int number;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Semantics(
      label: 'Misi $number ${isDone ? "selesai" : "belum selesai"}',
      excludeSemantics: true,
      child: CircleAvatar(
        radius: 15,
        backgroundColor: isDone ? scheme.primary : game.progressTrack,
        child: isDone
            ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
            : Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: tabularStyle(theme.textTheme.labelMedium)?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: isDone
            ? theme.colorScheme.primary
            : theme.extension<GameColors>()!.progressTrack,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

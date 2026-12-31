import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/slash_card.dart';
import '../../../utils/formatters.dart';

/// Visual face of a card; [drag] tints it with the pending decision.
class SlashCardFace extends StatelessWidget {
  const SlashCardFace({super.key, required this.card, this.drag = 0});

  final SlashCard card;
  final double drag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final isDeciding = drag.abs() > 24;
    final accent = drag < 0 ? game.monsterHpText : game.heroHpText;

    return Container(
      constraints: const BoxConstraints(minHeight: 176),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: game.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDeciding ? accent : game.outlineSubtle,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(card.icon, size: 40, color: scheme.primary),
          const SizedBox(height: 6),
          Text(
            card.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 2),
          Text(
            card.pitch,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Text(
            isDeciding
                ? (drag < 0 ? 'TEBAS!' : 'BAYAR!')
                : formatRupiah(card.price),
            textAlign: TextAlign.center,
            style: tabularStyle(theme.textTheme.titleMedium)?.copyWith(
              color: isDeciding ? accent : game.goldBadgeText,
            ),
          ),
        ],
      ),
    );
  }
}

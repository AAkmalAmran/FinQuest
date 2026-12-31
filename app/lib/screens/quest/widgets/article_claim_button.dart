import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';

/// Bottom CTA for claiming the article reward once the article is read to the end.
class ArticleClaimButton extends StatelessWidget {
  const ArticleClaimButton({
    super.key,
    required this.articleUrl,
    required this.readProgress,
    required this.isClaiming,
    required this.onClaim,
  });

  final String articleUrl;

  /// Furthest scroll position reached, from 0 to 1 (end of the article).
  final double readProgress;
  final bool isClaiming;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final alreadyClaimed = context.select<GameStore, bool>(
      (s) => s.isArticleClaimed(articleUrl),
    );
    final claimsToday = context.select<GameStore, int>(
      (s) => s.claimsTodayCount,
    );
    final currentBuff = context.select<GameStore, int>(
      (s) => s.gameState.attackBuff,
    );

    final canClaim = !alreadyClaimed &&
        readProgress >= 1 &&
        claimsToday < GameRules.maxQuestClaimsPerDay &&
        !isClaiming;

    final String buttonLabel;
    if (alreadyClaimed) {
      buttonLabel = 'Artikel Sudah Diklaim';
    } else if (claimsToday >= GameRules.maxQuestClaimsPerDay) {
      buttonLabel =
          'Batas Klaim Harian Penuh (${GameRules.maxQuestClaimsPerDay}/${GameRules.maxQuestClaimsPerDay})';
    } else if (readProgress < 1) {
      final percent = (readProgress * 100).floor();
      buttonLabel = 'Scroll sampai habis ($percent%)';
    } else {
      final buffGain = GameRules.questBuffGain(currentBuff);
      buttonLabel = buffGain > 0
          ? 'Klaim +$buffGain Buff ATK'
          : 'Klaim +${GameRules.questFullBuffGold} Gold';
    }

    return FilledButton.icon(
      onPressed: canClaim ? onClaim : null,
      icon: Icon(alreadyClaimed ? Icons.check_circle_outline : Icons.bolt),
      label: Text(buttonLabel, style: tabularStyle(null)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';

/// Bottom CTA button for claiming the +50 Attack Buff after reading an article.
class ArticleClaimButton extends StatelessWidget {
  const ArticleClaimButton({
    super.key,
    required this.articleUrl,
    required this.secondsRemaining,
    required this.isClaiming,
    required this.onClaim,
  });

  final String articleUrl;
  final int secondsRemaining;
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
        secondsRemaining == 0 &&
        claimsToday < GameRules.maxQuestClaimsPerDay &&
        currentBuff < GameRules.maxAttackBuff &&
        !isClaiming;

    final String buttonLabel;
    if (alreadyClaimed) {
      buttonLabel = 'Artikel Sudah Diklaim';
    } else if (claimsToday >= GameRules.maxQuestClaimsPerDay) {
      buttonLabel =
          'Batas Klaim Harian Penuh (${GameRules.maxQuestClaimsPerDay}/${GameRules.maxQuestClaimsPerDay})';
    } else if (currentBuff >= GameRules.maxAttackBuff) {
      buttonLabel = 'Buff Sudah Maksimal (+${GameRules.maxAttackBuff} ATK)';
    } else if (secondsRemaining > 0) {
      buttonLabel = 'Baca dulu... ($secondsRemaining dtk)';
    } else {
      buttonLabel = 'Klaim +${GameRules.questBuffPerArticle} Buff ATK';
    }

    return FilledButton.icon(
      onPressed: canClaim ? onClaim : null,
      icon: Icon(alreadyClaimed ? Icons.check_circle_outline : Icons.bolt),
      label: Text(buttonLabel, style: tabularStyle(null)),
    );
  }
}

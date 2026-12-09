import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/news_article.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class ArticleReaderSheet extends StatefulWidget {
  const ArticleReaderSheet({
    super.key,
    required this.article,
  });

  final NewsArticle article;

  @override
  State<ArticleReaderSheet> createState() => _ArticleReaderSheetState();
}

class _ArticleReaderSheetState extends State<ArticleReaderSheet> {
  int _secondsRemaining = GameRules.questCountdownSeconds;
  Timer? _timer;
  bool _isClaiming = false;

  @override
  void initState() {
    super.initState();
    final alreadyClaimed =
        context.read<GameStore>().isArticleClaimed(widget.article.url);
    if (!alreadyClaimed) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_secondsRemaining <= 1) {
          setState(() => _secondsRemaining = 0);
          timer.cancel();
        } else {
          setState(() => _secondsRemaining--);
        }
      });
    } else {
      _secondsRemaining = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _claim() async {
    if (_isClaiming || _secondsRemaining > 0) return;
    setState(() => _isClaiming = true);
    final result = await context.read<GameStore>().claimArticle(widget.article);
    if (!mounted) return;
    setState(() => _isClaiming = false);
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final alreadyClaimed = context.select<GameStore, bool>(
      (s) => s.isArticleClaimed(widget.article.url),
    );
    final claimsToday =
        context.select<GameStore, int>((s) => s.claimsTodayCount);
    final currentBuff =
        context.select<GameStore, int>((s) => s.gameState.attackBuff);

    final canClaim = !alreadyClaimed &&
        _secondsRemaining == 0 &&
        claimsToday < GameRules.maxQuestClaimsPerDay &&
        currentBuff < GameRules.maxAttackBuff &&
        !_isClaiming;

    String buttonLabel;
    if (alreadyClaimed) {
      buttonLabel = 'Artikel Sudah Diklaim';
    } else if (claimsToday >= GameRules.maxQuestClaimsPerDay) {
      buttonLabel = 'Batas Klaim Harian Penuh (3/3)';
    } else if (currentBuff >= GameRules.maxAttackBuff) {
      buttonLabel = 'Buff Sudah Maksimal (+150 ATK)';
    } else if (_secondsRemaining > 0) {
      buttonLabel = 'Baca dulu... ($_secondsRemaining dtk)';
    } else {
      buttonLabel = 'Klaim +50 Buff ATK';
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.74,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: game.outlineSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Row(
                children: [
                  StatPillBadge(
                    label: widget.article.category,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    compact: true,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.article.sourceName,
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Tutup',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.article.title,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatDate(widget.article.publishedAt),
                        style: tabularStyle(theme.textTheme.bodySmall),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.article.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        (widget.article.content != null &&
                                widget.article.content!.trim().isNotEmpty)
                            ? widget.article.content!
                            : 'Menabung secara konsisten dan menghindari pengeluaran impulsif adalah kunci bertahan di Arena FinQuest. Gunakan wawasan bisnis ini untuk menjaga batas anggaran harian tetap aman.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: canClaim ? _claim : null,
                icon: Icon(
                  alreadyClaimed ? Icons.check_circle_outline : Icons.bolt,
                ),
                label: Text(
                  buttonLabel,
                  style: tabularStyle(null),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/news_article.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import 'article_claim_button.dart';
import 'article_reader_header.dart';

/// Modal reader that unlocks the claim once the article is scrolled to its end.
class ArticleReaderSheet extends StatefulWidget {
  const ArticleReaderSheet({super.key, required this.article});

  final NewsArticle article;

  @override
  State<ArticleReaderSheet> createState() => _ArticleReaderSheetState();
}

class _ArticleReaderSheetState extends State<ArticleReaderSheet> {
  static const String _fallbackContent =
      'Menabung secara konsisten dan menghindari pengeluaran impulsif adalah '
      'kunci bertahan di Arena FinQuest. Gunakan wawasan bisnis ini untuk '
      'menjaga batas anggaran harian tetap aman.';

  /// Remaining scroll extent that still counts as the end of the article.
  static const double _endTolerance = 24;

  final ValueNotifier<double> _readProgress = ValueNotifier(0);
  bool _isClaiming = false;

  @override
  void initState() {
    super.initState();
    final alreadyClaimed = context.read<GameStore>().isArticleClaimed(
      widget.article.url,
    );
    if (alreadyClaimed) _readProgress.value = 1;
  }

  /// Keeps the furthest progress so scrolling back up never locks the claim.
  bool _updateProgress(ScrollMetrics metrics) {
    final progress = metrics.extentAfter <= _endTolerance
        ? 1.0
        : metrics.pixels / metrics.maxScrollExtent;
    _readProgress.value = max(_readProgress.value, progress.clamp(0.0, 1.0));
    return false;
  }

  @override
  void dispose() {
    _readProgress.dispose();
    super.dispose();
  }

  Future<void> _claim() async {
    if (_isClaiming || _readProgress.value < 1) return;
    setState(() => _isClaiming = true);
    final result = await context.read<GameStore>().claimArticle(widget.article);
    if (!mounted) return;
    setState(() => _isClaiming = false);
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bodyText =
        (widget.article.content != null &&
            widget.article.content!.trim().isNotEmpty)
        ? widget.article.content!
        : _fallbackContent;

    return DraggableScrollableSheet(
      expand: false,
      // Opens fully so the first drag scrolls the text, not the sheet.
      initialChildSize: 0.94,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArticleReaderHeader(
                category: widget.article.category,
                sourceName: widget.article.sourceName,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: NotificationListener<ScrollMetricsNotification>(
                  // Covers short articles that fit without any scrolling.
                  onNotification: (n) => _updateProgress(n.metrics),
                  child: NotificationListener<ScrollUpdateNotification>(
                    onNotification: (n) => _updateProgress(n.metrics),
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
                            formatShortDate(widget.article.publishedAt),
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
                            bodyText,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<double>(
                valueListenable: _readProgress,
                builder: (_, progress, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinearProgressIndicator(
                      value: progress,
                      semanticsLabel: 'Progres membaca',
                      borderRadius: BorderRadius.circular(999),
                    ),
                    const SizedBox(height: 10),
                    ArticleClaimButton(
                      articleUrl: widget.article.url,
                      readProgress: progress,
                      isClaiming: _isClaiming,
                      onClaim: _claim,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

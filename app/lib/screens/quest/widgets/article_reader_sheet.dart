import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/news_article.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import 'article_claim_button.dart';
import 'article_reader_header.dart';

/// Modal reader with a 10-second reading countdown before claiming +50 ATK buff.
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

  int _secondsRemaining = GameRules.questCountdownSeconds;
  Timer? _timer;
  bool _isClaiming = false;

  @override
  void initState() {
    super.initState();
    final alreadyClaimed =
        context.read<GameStore>().isArticleClaimed(widget.article.url);
    if (alreadyClaimed) {
      _secondsRemaining = 0;
      return;
    }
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
    final bodyText = (widget.article.content != null &&
            widget.article.content!.trim().isNotEmpty)
        ? widget.article.content!
        : _fallbackContent;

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
              ArticleReaderHeader(
                category: widget.article.category,
                sourceName: widget.article.sourceName,
                onClose: () => Navigator.of(context).pop(),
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
                        bodyText,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ArticleClaimButton(
                articleUrl: widget.article.url,
                secondsRemaining: _secondsRemaining,
                isClaiming: _isClaiming,
                onClaim: _claim,
              ),
            ],
          ),
        );
      },
    );
  }
}

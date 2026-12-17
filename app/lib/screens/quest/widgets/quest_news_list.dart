import 'package:flutter/material.dart';

import '../../../models/game_results.dart';
import '../../../models/news_article.dart';
import '../../../widgets/responsive_body.dart';
import '../../../widgets/state_view.dart';
import 'news_card.dart';
import 'news_notice_banner.dart';
import 'news_search_bar.dart';
import 'quest_progress_card.dart';

/// Scrollable Quest feed combining daily progress header, search, notice, and news cards.
class QuestNewsList extends StatelessWidget {
  const QuestNewsList({
    super.key,
    required this.claimsToday,
    required this.attackBuff,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.result,
    required this.articles,
    required this.claimedUrls,
    required this.onRefresh,
    required this.onOpenArticle,
  });

  final int claimsToday;
  final int attackBuff;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final NewsFetchResult result;
  final List<NewsArticle> articles;
  final Set<String> claimedUrls;
  final Future<void> Function() onRefresh;
  final ValueChanged<NewsArticle> onOpenArticle;

  @override
  Widget build(BuildContext context) {
    final hasQuery = searchQuery.isNotEmpty;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ResponsiveBody(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                QuestProgressCard(
                  claimsToday: claimsToday,
                  attackBuff: attackBuff,
                ),
                const SizedBox(height: 12),
                NewsSearchBar(
                  controller: searchController,
                  query: searchQuery,
                  onChanged: onSearchChanged,
                  onClear: onClearSearch,
                ),
                if (result.notice != null) ...[
                  const SizedBox(height: 10),
                  NewsNoticeBanner(
                    notice: result.notice!,
                    kind: result.kind,
                    onRetry: onRefresh,
                  ),
                ],
              ],
            ),
          ),
          if (articles.isEmpty)
            AppEmptyView(
              icon: Icons.newspaper_outlined,
              message: hasQuery
                  ? 'Tidak ada berita yang cocok dengan pencarianmu.'
                  : 'Belum ada berita bisnis tersedia.',
              actionLabel: hasQuery ? 'Hapus Pencarian' : 'Coba Lagi',
              onAction: hasQuery ? onClearSearch : onRefresh,
            )
          else
            ...articles.map(
              (article) => ResponsiveBody(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: NewsCard(
                  article: article,
                  isClaimed: claimedUrls.contains(article.url),
                  onTap: () => onOpenArticle(article),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/game_results.dart';
import '../../models/news_article.dart';
import '../../providers/game_rules.dart';
import '../../providers/game_store.dart';
import '../../services/news_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_view.dart';
import 'widgets/article_reader_sheet.dart';
import 'widgets/news_card.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  final NewsService _newsService = NewsService();
  final TextEditingController _searchController = TextEditingController();
  late Future<NewsFetchResult> _newsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _newsFuture = _newsService.fetchFinancialNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadNews() {
    setState(() {
      _newsFuture = _newsService.fetchFinancialNews();
    });
  }

  Future<void> _openReader(NewsArticle article) async {
    final result = await showModalBottomSheet<ArticleClaimResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ArticleReaderSheet(article: article),
    );
    if (!mounted || result == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final claimsToday =
        context.select<GameStore, int>((s) => s.claimsTodayCount);
    final attackBuff =
        context.select<GameStore, int>((s) => s.gameState.attackBuff);
    final claimedUrls = context.select<GameStore, Set<String>>(
      (s) => s.claimedArticles.map((e) => e.url).toSet(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Misi Harian & Berita'),
        actions: [
          IconButton(
            onPressed: _reloadNews,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Berita',
          ),
        ],
      ),
      body: FutureBuilder<NewsFetchResult>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingView(message: 'Memuat berita bisnis...');
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return AppErrorView(
              message: 'Gagal memuat daftar misi berita.',
              onRetry: _reloadNews,
            );
          }

          final result = snapshot.data!;
          final query = _searchQuery.trim().toLowerCase();
          final articles = query.isEmpty
              ? result.articles
              : result.articles.where((article) {
                  return article.title.toLowerCase().contains(query) ||
                      article.description.toLowerCase().contains(query) ||
                      article.category.toLowerCase().contains(query);
                }).toList();

          return RefreshIndicator(
            onRefresh: () async => _reloadNews(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ResponsiveBody(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: scheme.primary,
                                  child: Icon(
                                    Icons.menu_book_rounded,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Quest Harian: Literasi Finansial',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$claimsToday/${GameRules.maxQuestClaimsPerDay} diklaim hari ini • Maks +150 ATK',
                                        style: tabularStyle(
                                          theme.textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatPillBadge(
                                  label: '+$attackBuff ATK',
                                  icon: Icons.bolt,
                                  backgroundColor: game.buffBadgeFill,
                                  foregroundColor: game.buffBadgeText,
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: List.generate(
                                GameRules.maxQuestClaimsPerDay,
                                (index) {
                                  final filled = index < claimsToday;
                                  return Expanded(
                                    child: Container(
                                      height: 8,
                                      margin: EdgeInsets.only(
                                        right: index < 2 ? 8 : 0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: filled
                                            ? scheme.primary
                                            : game.progressTrack,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Cari topik berita / tips...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                        ),
                      ),
                      if (result.notice != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: scheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  result.notice!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (articles.isEmpty)
                  AppEmptyView(
                    icon: Icons.newspaper_outlined,
                    message: _searchQuery.isNotEmpty
                        ? 'Tidak ada berita yang cocok dengan pencarianmu.'
                        : 'Belum ada berita bisnis tersedia.',
                    actionLabel:
                        _searchQuery.isNotEmpty ? 'Hapus Pencarian' : 'Coba Lagi',
                    onAction: () {
                      if (_searchQuery.isNotEmpty) {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      } else {
                        _reloadNews();
                      }
                    },
                  )
                else
                  ...articles.map(
                    (article) => ResponsiveBody(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: NewsCard(
                        article: article,
                        isClaimed: claimedUrls.contains(article.url),
                        onTap: () => _openReader(article),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

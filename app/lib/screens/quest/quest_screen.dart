import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/game_results.dart';
import '../../models/game_state.dart';
import '../../models/news_article.dart';
import '../../providers/game_rules.dart';
import '../../providers/game_store.dart';
import '../../services/news_service.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import '../widgets/tab_page_header.dart';
import 'widgets/article_reader_sheet.dart';
import 'widgets/quest_news_list.dart';
import 'widgets/quest_reward_dialog.dart';
import 'widgets/quest_skeleton.dart';

/// Quest tab displaying daily reading buff progress and financial news articles.
class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key, this.newsService});

  final NewsService? newsService;

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  late final NewsService _newsService;
  final TextEditingController _searchController = TextEditingController();
  late Future<NewsFetchResult> _newsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _newsService = widget.newsService ?? NewsService();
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

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  List<NewsArticle> _filterArticles(List<NewsArticle> source) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return source;
    return source.where((article) {
      return article.title.toLowerCase().contains(query) ||
          article.description.toLowerCase().contains(query) ||
          article.category.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openReader(NewsArticle article) async {
    final result = await showModalBottomSheet<ArticleClaimResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ArticleReaderSheet(article: article),
    );
    if (!mounted || result == null) return;
    if (result.success) {
      final claimsToday = context.read<GameStore>().claimsTodayCount;
      await showQuestRewardDialog(
        context,
        result: result,
        stepsUntilChest: GameRules.maxQuestClaimsPerDay - claimsToday,
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  Widget _buildHeaderState(GameState state, Widget body) {
    return ResponsiveBody(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabPageHeader(title: 'Misi Harian & Berita', state: state),
          Expanded(child: body),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isStoreLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final claimsToday = context.select<GameStore, int>((s) => s.claimsTodayCount);
    final attackBuff = context.select<GameStore, int>((s) => s.gameState.attackBuff);
    final streakDays = context.select<GameStore, int>((s) => s.questStreakDays);
    final claimDates = context.select<GameStore, Set<String>>((s) => s.questClaimDates);
    final claimedUrls = context.select<GameStore, Set<String>>(
      (s) => s.claimedArticles.map((e) => e.url).toSet(),
    );

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<NewsFetchResult>(
          future: _newsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return QuestSkeleton(state: isStoreLoading ? null : state);
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return _buildHeaderState(
                state,
                AppErrorView(
                  message: 'Gagal memuat daftar misi berita.',
                  onRetry: _reloadNews,
                ),
              );
            }

            final result = snapshot.data!;
            return QuestNewsList(
              state: state,
              claimsToday: claimsToday,
              attackBuff: attackBuff,
              streakDays: streakDays,
              claimDates: claimDates,
              searchController: _searchController,
              searchQuery: _searchQuery,
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onClearSearch: _clearSearch,
              result: result,
              articles: _filterArticles(result.articles),
              claimedUrls: claimedUrls,
              onRefresh: () async => _reloadNews(),
              onOpenArticle: _openReader,
            );
          },
        ),
      ),
    );
  }
}

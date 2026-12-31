import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/claimed_article.dart';
import 'package:finquest/models/game_results.dart';
import 'package:finquest/models/news_article.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/quest/quest_screen.dart';
import 'package:finquest/services/news_service.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:finquest/widgets/hero_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

class _StubNewsService extends NewsService {
  _StubNewsService(this.handler);

  final Future<NewsFetchResult> Function(int callCount) handler;
  int calls = 0;

  @override
  Future<NewsFetchResult> fetchFinancialNews() {
    calls += 1;
    return handler(calls);
  }
}

List<NewsArticle> _sampleArticles() {
  final now = DateTime(2026, 12, 17, 10);
  return [
    NewsArticle(
      url: 'https://finquest.local/articles/dana-darurat',
      title: 'Cara Menyiapkan Dana Darurat Ideal',
      description: 'Sisihkan minimal 10% pemasukan untuk proteksi keuangan.',
      sourceName: 'FinQuest Daily',
      category: 'Literasi Finansial',
      publishedAt: now,
      content: List.filled(
        40,
        'Konten lengkap tips dana darurat untuk pahlawan finansial.',
      ).join('\n\n'),
    ),
    NewsArticle(
      url: 'https://finquest.local/articles/hemat-kopi',
      title: 'Menekan Kebiasaan Beli Kopi Harian',
      description: 'Hemat Rp 30.000 sehari untuk mempercepat target tabungan.',
      sourceName: 'Warta Hemat',
      category: 'Gaya Hidup',
      publishedAt: now,
      content: 'Konten lengkap penghematan kopi kekinian.',
    ),
  ];
}

/// Tall enough to build both news cards below the quest, streak, and game cards.
void _useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

ClaimedArticle _oldClaim(int daysAgo, int index) {
  final now = DateTime.now();
  return ClaimedArticle(
    url: 'https://finquest.local/old/$daysAgo-$index',
    claimedDate: dateKey(DateTime(now.year, now.month, now.day - daysAgo)),
  );
}

Future<void> _scrollArticleToEnd(WidgetTester tester) async {
  final reader = find.descendant(
    of: find.byType(DraggableScrollableSheet),
    matching: find.byType(SingleChildScrollView),
  );
  for (var i = 0; i < 40; i++) {
    if (find.textContaining('Scroll sampai habis').evaluate().isEmpty) return;
    await tester.drag(reader, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  fail('The end of the article was never reached.');
}

Future<void> _readAndClaim(WidgetTester tester, String title, String button) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
  await _scrollArticleToEnd(tester);
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
}

Future<GameStore> _createInitializedStore({FakeDatabaseHelper? db}) async {
  final store = GameStore(
    databaseHelper: db ?? FakeDatabaseHelper(),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  return store;
}

Widget _wrapQuestApp(
  GameStore store,
  NewsService newsService, {
  ThemeData? theme,
}) {
  return ChangeNotifierProvider<GameStore>.value(
    value: store,
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: QuestScreen(newsService: newsService),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('QuestScreen filters articles by search query and supports notice retry', (
    tester,
  ) async {
    _useTallPhone(tester);

    final store = await _createInitializedStore();
    final newsService = _StubNewsService((callCount) async {
      if (callCount == 1) {
        return NewsFetchResult(
          articles: _sampleArticles(),
          isFallback: true,
          kind: NewsNoticeKind.offline,
          notice: 'Tidak ada koneksi internet.',
        );
      }
      return NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
        kind: NewsNoticeKind.none,
      );
    });

    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
    expect(find.text('Misi Harian & Berita'), findsOneWidget);
    expect(find.byType(HeroAvatar), findsOneWidget);
    expect(find.text('Quest Harian: Literasi Finansial'), findsOneWidget);
    expect(find.text('0/3 diklaim hari ini • Maks +150 ATK'), findsOneWidget);
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsOneWidget);
    expect(find.text('Menekan Kebiasaan Beli Kopi Harian'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.byTooltip('Muat Ulang Berita'));
    await tester.pumpAndSettle();
    expect(newsService.calls, 2);
    expect(find.text('Tidak ada koneksi internet.'), findsNothing);

    await tester.enterText(find.byType(TextField), 'kopi');
    await tester.pump();
    expect(find.text('Menekan Kebiasaan Beli Kopi Harian'), findsOneWidget);
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsNothing);

    await tester.tap(find.byTooltip('Hapus Pencarian'));
    await tester.pump();
    expect(find.text('Cara Menyiapkan Dana Darurat Ideal'), findsOneWidget);
  });

  testWidgets('ArticleReaderSheet requires scrolling to the end, claims +50 ATK buff, and blocks duplicate claims', (
    tester,
  ) async {
    _useTallPhone(tester);
    final store = await _createInitializedStore();
    final newsService = _StubNewsService((_) async {
      return NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
        kind: NewsNoticeKind.none,
      );
    });

    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cara Menyiapkan Dana Darurat Ideal'));
    await tester.pumpAndSettle();

    expect(find.text('Scroll sampai habis (0%)'), findsOneWidget);
    // Waiting alone no longer unlocks the claim.
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Klaim +50 Buff ATK'), findsNothing);

    await _scrollArticleToEnd(tester);

    expect(find.text('Klaim +50 Buff ATK'), findsOneWidget);
    await tester.tap(find.text('Klaim +50 Buff ATK'));
    await tester.pumpAndSettle();

    expect(store.gameState.attackBuff, 50);
    expect(store.claimsTodayCount, 1);

    // The celebration dialog replaces the old success SnackBar.
    expect(find.text('Misi Selesai!'), findsOneWidget);
    expect(find.text('+10 XP'), findsOneWidget);
    expect(find.text('2 misi lagi untuk membuka peti.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Mantap!'));
    await tester.pumpAndSettle();

    expect(find.text('Streak 1 hari'), findsOneWidget);
    expect(find.text('Selesaikan 2 misi lagi untuk membuka peti.'), findsOneWidget);
    expect(find.text('1/3 diklaim hari ini • Maks +150 ATK'), findsOneWidget);
    expect(find.text('+50 ATK'), findsOneWidget);
    expect(find.text('Sudah Diklaim'), findsOneWidget);

    // Reopening the same claimed article disables re-claiming immediately.
    await tester.ensureVisible(find.text('Cara Menyiapkan Dana Darurat Ideal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cara Menyiapkan Dana Darurat Ideal'));
    await tester.pumpAndSettle();
    expect(find.text('Artikel Sudah Diklaim'), findsOneWidget);
  });

  testWidgets('a short article that needs no scrolling can be claimed directly', (
    tester,
  ) async {
    _useTallPhone(tester);
    final store = await _createInitializedStore();
    final newsService = _StubNewsService(
      (_) async => NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
      ),
    );
    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Menekan Kebiasaan Beli Kopi Harian'));
    await tester.pumpAndSettle();
    expect(find.text('Klaim +50 Buff ATK'), findsOneWidget);
  });

  testWidgets('third claim with a full buff opens the chest and shows level-up', (
    tester,
  ) async {
    _useTallPhone(tester);
    final base = FakeDatabaseHelper();
    final db = FakeDatabaseHelper(
      initialGameState: base.gameState.copyWith(attackBuff: 150, exp: 95),
      initialClaimedArticles: [
        _oldClaim(1, 0),
        _oldClaim(0, 0),
        _oldClaim(0, 1),
      ],
    );
    final store = await _createInitializedStore(db: db);
    final newsService = _StubNewsService(
      (_) async => NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
      ),
    );

    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();
    expect(find.text('Tinggal 1 misi lagi untuk membuka peti!'), findsOneWidget);
    expect(find.text('Streak 2 hari'), findsOneWidget);
    expect(find.text('1 hari lagi untuk bonus +30 Gold.'), findsOneWidget);

    await _readAndClaim(
      tester,
      'Cara Menyiapkan Dana Darurat Ideal',
      'Klaim +15 Gold',
    );

    expect(find.textContaining('Terbuka!'), findsOneWidget);
    expect(find.text('Naik ke Level 2!'), findsOneWidget);
    expect(find.text('Buff ATK sudah penuh, diganti Gold.'), findsOneWidget);
    expect(find.text('+${store.gameState.gold} Gold'), findsOneWidget);
    expect(store.gameState.gold, greaterThanOrEqualTo(35));

    await tester.tap(find.text('Mantap!'));
    await tester.pumpAndSettle();
    expect(find.text('Peti hari ini sudah dibuka. Kembali besok!'), findsOneWidget);
  });

  testWidgets('unclaimed today warns about the streak and chest odds are disclosed', (
    tester,
  ) async {
    final store = await _createInitializedStore(
      db: FakeDatabaseHelper(initialClaimedArticles: [_oldClaim(1, 0)]),
    );
    final newsService = _StubNewsService(
      (_) async => NewsFetchResult(
        articles: _sampleArticles(),
        isFallback: false,
      ),
    );
    await tester.pumpWidget(_wrapQuestApp(store, newsService));
    await tester.pumpAndSettle();
    expect(
      find.text('Selesaikan 1 misi hari ini agar streak berlanjut!'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Lihat isi peti harta'));
    await tester.pumpAndSettle();
    for (final tier in ChestTier.values) {
      expect(find.text(tier.label), findsOneWidget);
      expect(find.text('${tier.chancePercent}%'), findsOneWidget);
    }
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('reward UI fits 360x640 with large text in $name mode', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final store = await _createInitializedStore(
        db: FakeDatabaseHelper(
          initialClaimedArticles: [_oldClaim(0, 0), _oldClaim(0, 1)],
        ),
      );
      final newsService = _StubNewsService(
        (_) async => NewsFetchResult(
          articles: _sampleArticles(),
          isFallback: false,
        ),
      );
      await tester.pumpWidget(_wrapQuestApp(store, newsService, theme: theme));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Lihat isi peti harta'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(180, 5));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Cara Menyiapkan Dana Darurat Ideal'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await _readAndClaim(
        tester,
        'Cara Menyiapkan Dana Darurat Ideal',
        'Klaim +50 Buff ATK',
      );
      expect(find.textContaining('Terbuka!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

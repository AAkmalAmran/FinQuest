import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_endpoints.dart';
import '../models/game_results.dart';
import '../models/news_article.dart';
import 'finquest_articles.dart';

/// Provides the bundled FinQuest articles, or NewsAPI headlines when a key is set.
class NewsService {
  NewsService({
    http.Client? client,
    String? apiKey,
    this.timeout = const Duration(seconds: 10),
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiEndpoints.newsApiKey;

  final http.Client _client;
  final String _apiKey;
  final Duration timeout;

  List<NewsArticle> _libraryArticles() =>
      FinquestArticles.editionFor(DateTime.now());

  Future<NewsFetchResult> fetchFinancialNews() async {
    final trimmedKey = _apiKey.trim();
    if (trimmedKey.isEmpty) {
      return NewsFetchResult(articles: _libraryArticles(), isFallback: false);
    }

    final uri = ApiEndpoints.newsTopHeadlines(apiKey: trimmedKey);

    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          return NewsFetchResult(
            articles: _libraryArticles(),
            isFallback: true,
            kind: NewsNoticeKind.httpError,
            notice:
                'Format respons berita tidak valid. Menampilkan berita bisnis lokal sementara.',
          );
        }

        final rawList = decoded['articles'] as List<dynamic>? ?? const [];
        final articles = rawList
            .whereType<Map<String, dynamic>>()
            .where((item) {
              final title = (item['title'] as String?) ?? '';
              final url = (item['url'] as String?) ?? '';
              return url.isNotEmpty &&
                  title.isNotEmpty &&
                  !title.contains('[Removed]');
            })
            .map(NewsArticle.fromNewsApi)
            .toList();

        if (articles.isEmpty) {
          return NewsFetchResult(
            articles: _libraryArticles(),
            isFallback: true,
            kind: NewsNoticeKind.empty,
            notice:
                'Belum ada berita terbaru dari server. Menampilkan berita lokal.',
          );
        }
        return NewsFetchResult(
          articles: articles,
          isFallback: false,
          kind: NewsNoticeKind.none,
        );
      }

      final (kind, errorNotice) = switch (response.statusCode) {
        401 => (
            NewsNoticeKind.unauthorized,
            'API key tidak valid. Periksa kembali key NewsAPI kamu. (Menampilkan berita lokal.)',
          ),
        429 => (
            NewsNoticeKind.rateLimited,
            'Kuota NewsAPI hari ini habis. Coba lagi besok. (Menampilkan berita lokal.)',
          ),
        _ => (
            NewsNoticeKind.httpError,
            'Gagal memuat berita online (${response.statusCode}), menampilkan berita lokal.',
          ),
      };
      return NewsFetchResult(
        articles: _libraryArticles(),
        isFallback: true,
        kind: kind,
        notice: errorNotice,
      );
    } on SocketException {
      return NewsFetchResult(
        articles: _libraryArticles(),
        isFallback: true,
        kind: NewsNoticeKind.offline,
        notice:
            'Tidak ada koneksi internet. Misi harian butuh internet; fitur lain tetap bisa dipakai. (Menampilkan berita lokal.)',
      );
    } on TimeoutException {
      return NewsFetchResult(
        articles: _libraryArticles(),
        isFallback: true,
        kind: NewsNoticeKind.timeout,
        notice: 'Koneksi terlalu lama. Coba lagi. (Menampilkan berita lokal.)',
      );
    } catch (_) {
      return NewsFetchResult(
        articles: _libraryArticles(),
        isFallback: true,
        kind: NewsNoticeKind.httpError,
        notice:
            'Terjadi kendala jaringan. Menampilkan berita bisnis lokal sementara.',
      );
    }
  }
}

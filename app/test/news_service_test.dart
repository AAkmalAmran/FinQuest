import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:finquest/models/game_results.dart';
import 'package:finquest/providers/game_rules.dart';
import 'package:finquest/services/finquest_articles.dart';
import 'package:finquest/services/news_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('NewsService', () {
    test('serves the bundled daily edition without network when API key is missing', () async {
      final client = MockClient((_) async => fail('No request is expected.'));
      final result =
          await NewsService(client: client, apiKey: '   ').fetchFinancialNews();

      expect(result.isFallback, false);
      expect(result.kind, NewsNoticeKind.none);
      expect(result.notice, isNull);
      expect(result.articles.length, FinquestArticles.articlesPerDay);
    });

    test('daily editions rotate the whole library with unique claim URLs', () {
      final days = FinquestArticles.libraryLength ~/ FinquestArticles.articlesPerDay;
      final titles = <String>{};
      final urls = <String>{};
      for (var i = 0; i <= days; i++) {
        final edition =
            FinquestArticles.editionFor(DateTime(2026, 12, 30 + i, 23, 59));
        expect(edition.length, greaterThan(GameRules.maxQuestClaimsPerDay));
        for (final article in edition) {
          titles.add(article.title);
          urls.add(article.url);
          expect(article.content!.split('\n\n').length, greaterThanOrEqualTo(6));
        }
      }
      expect(titles.length, FinquestArticles.libraryLength);
      expect(urls.length, (days + 1) * FinquestArticles.articlesPerDay);

      final morning = FinquestArticles.editionFor(DateTime(2026, 12, 30, 1));
      final night = FinquestArticles.editionFor(DateTime(2026, 12, 30, 23));
      expect(morning.map((a) => a.url), night.map((a) => a.url));
    });

    test('parses HTTP 200 articles and filters [Removed] entries', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'newsapi.org');
        expect(request.url.queryParameters['category'], 'business');
        expect(request.url.queryParameters['country'], 'us');
        expect(request.url.queryParameters['apiKey'], 'test-key');

        return http.Response(
          jsonEncode({
            'status': 'ok',
            'articles': [
              {
                'title': '[Removed]',
                'url': 'https://example.com/removed',
              },
              {
                'title': 'Empty URL should be ignored',
                'url': '',
              },
              {
                'title': 'Inflation cools slightly in Q4',
                'description': 'Consumer prices stabilize across major sectors.',
                'url': 'https://example.com/business-1',
                'source': {'name': 'BizDaily'},
                'publishedAt': '2026-12-17T01:00:00Z',
                'content': 'Full article content here.',
              },
            ],
          }),
          200,
        );
      });

      final service = NewsService(client: client, apiKey: 'test-key');
      final result = await service.fetchFinancialNews();

      expect(result.isFallback, false);
      expect(result.kind, NewsNoticeKind.none);
      expect(result.notice, isNull);
      expect(result.articles.length, 1);
      expect(result.articles.first.title, 'Inflation cools slightly in Q4');
      expect(result.articles.first.sourceName, 'BizDaily');
    });

    test('falls back cleanly when 200 payload has no usable articles', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'articles': [
              {'title': '[Removed]', 'url': 'https://example.com/x'},
            ],
          }),
          200,
        );
      });

      final service = NewsService(client: client, apiKey: 'test-key');
      final result = await service.fetchFinancialNews();

      expect(result.isFallback, true);
      expect(result.kind, NewsNoticeKind.empty);
      expect(result.articles, isNotEmpty);
    });

    test('maps HTTP 401 and 429 to Indonesian messages and fallback list', () async {
      final client401 = MockClient((_) async => http.Response('{}', 401));
      final res401 =
          await NewsService(client: client401, apiKey: 'bad-key').fetchFinancialNews();
      expect(res401.isFallback, true);
      expect(res401.kind, NewsNoticeKind.unauthorized);
      expect(res401.notice, contains('API key tidak valid'));
      expect(res401.articles, isNotEmpty);

      final client429 = MockClient((_) async => http.Response('{}', 429));
      final res429 =
          await NewsService(client: client429, apiKey: 'key').fetchFinancialNews();
      expect(res429.isFallback, true);
      expect(res429.kind, NewsNoticeKind.rateLimited);
      expect(res429.notice, contains('Kuota NewsAPI hari ini habis'));
    });

    test('maps HTTP 500, SocketException, and TimeoutException safely', () async {
      final client500 = MockClient((_) async => http.Response('err', 500));
      final res500 =
          await NewsService(client: client500, apiKey: 'key').fetchFinancialNews();
      expect(res500.isFallback, true);
      expect(res500.kind, NewsNoticeKind.httpError);

      final clientOffline = MockClient(
        (_) async => throw const SocketException('No internet'),
      );
      final resOffline =
          await NewsService(client: clientOffline, apiKey: 'key').fetchFinancialNews();
      expect(resOffline.isFallback, true);
      expect(resOffline.kind, NewsNoticeKind.offline);
      expect(resOffline.notice, contains('Tidak ada koneksi internet'));

      final clientTimeout = MockClient(
        (_) async => throw TimeoutException('Timed out'),
      );
      final resTimeout =
          await NewsService(client: clientTimeout, apiKey: 'key').fetchFinancialNews();
      expect(resTimeout.isFallback, true);
      expect(resTimeout.kind, NewsNoticeKind.timeout);
      expect(resTimeout.notice, contains('Koneksi terlalu lama'));
    });
  });
}

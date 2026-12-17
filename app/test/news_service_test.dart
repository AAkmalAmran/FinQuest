import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:finquest/models/game_results.dart';
import 'package:finquest/services/news_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('NewsService', () {
    test('fetches free ANTARA Ekonomi RSS feed when API key is missing', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'www.antaranews.com');
        expect(request.url.path, '/rss/ekonomi.xml');
        return http.Response(
          '''
          <?xml version="1.0" encoding="UTF-8"?>
          <rss version="2.0" xmlns:media="http://search.yahoo.com/mrss/" xmlns:content="http://purl.org/rss/1.0/modules/content/">
            <channel>
              <item>
                <title>UMP &amp; UMK Naik di 2027</title>
                <link>https://www.antaranews.com/berita/123/ump-naik</link>
                <pubDate>Wed, 16 Dec 2026 12:35:17 +0700</pubDate>
                <description><![CDATA[<img src="https://img.antaranews.com/test.jpg" />Ringkasan berita ekonomi Indonesia.]]></description>
                <content:encoded><![CDATA[Isi lengkap berita ekonomi Indonesia.]]></content:encoded>
                <media:content url="https://img.antaranews.com/test.jpg" medium="image" />
              </item>
            </channel>
          </rss>
          ''',
          200,
          headers: {'content-type': 'application/xml; charset=utf-8'},
        );
      });
      final service = NewsService(client: client, apiKey: '   ');

      final result = await service.fetchFinancialNews();

      expect(result.isFallback, false);
      expect(result.kind, NewsNoticeKind.none);
      expect(result.articles.length, 1);
      expect(result.articles.first.title, 'UMP & UMK Naik di 2027');
      expect(result.articles.first.sourceName, 'ANTARA Ekonomi');
      expect(result.articles.first.imageUrl, 'https://img.antaranews.com/test.jpg');
      expect(result.articles.first.content, 'Isi lengkap berita ekonomi Indonesia.');
    });

    test('falls back to local news when API key is missing and device is offline', () async {
      final client = MockClient(
        (_) async => throw const SocketException('No internet'),
      );
      final service = NewsService(client: client, apiKey: '');

      final result = await service.fetchFinancialNews();

      expect(result.isFallback, true);
      expect(result.kind, NewsNoticeKind.offline);
      expect(result.articles, isNotEmpty);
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

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_endpoints.dart';
import '../models/game_results.dart';
import '../models/news_article.dart';

/// Fetches business headlines from NewsAPI with automatic local Indonesian fallback.
class NewsService {
  NewsService({
    http.Client? client,
    String? apiKey,
    this.timeout = const Duration(seconds: 10),
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _apiKey = apiKey ?? ApiEndpoints.newsApiKey;

  final http.Client _client;
  final bool _ownsClient;
  final String _apiKey;
  final Duration timeout;

  Future<NewsFetchResult> fetchFinancialNews() async {
    final trimmedKey = _apiKey.trim();
    if (trimmedKey.isEmpty) {
      return _fetchPublicRssNews();
    }

    final uri = ApiEndpoints.newsTopHeadlines(apiKey: trimmedKey);

    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          return NewsFetchResult(
            articles: _dummyIndonesianNews(),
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
            articles: _dummyIndonesianNews(),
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
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: kind,
        notice: errorNotice,
      );
    } on SocketException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.offline,
        notice:
            'Tidak ada koneksi internet. Misi harian butuh internet; fitur lain tetap bisa dipakai. (Menampilkan berita lokal.)',
      );
    } on TimeoutException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.timeout,
        notice: 'Koneksi terlalu lama. Coba lagi. (Menampilkan berita lokal.)',
      );
    } catch (_) {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.httpError,
        notice:
            'Terjadi kendala jaringan. Menampilkan berita bisnis lokal sementara.',
      );
    } finally {
      if (_ownsClient) {
        _client.close();
      }
    }
  }

  Future<NewsFetchResult> _fetchPublicRssNews() async {
    try {
      final response =
          await _client.get(ApiEndpoints.freeRssEconomyFeed).timeout(timeout);
      if (response.statusCode == 200) {
        final articles = _parseRssItems(response.body);
        if (articles.isNotEmpty) {
          return NewsFetchResult(
            articles: articles,
            isFallback: false,
            kind: NewsNoticeKind.none,
          );
        }
        return NewsFetchResult(
          articles: _dummyIndonesianNews(),
          isFallback: true,
          kind: NewsNoticeKind.empty,
          notice:
              'Belum ada berita terbaru dari feed RSS. Menampilkan berita lokal.',
        );
      }

      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.httpError,
        notice:
            'Gagal memuat feed berita (${response.statusCode}), menampilkan berita lokal.',
      );
    } on SocketException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.offline,
        notice:
            'Tidak ada koneksi internet. Menampilkan berita bisnis lokal agar Misi Harian tetap bisa dijalankan.',
      );
    } on TimeoutException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.timeout,
        notice: 'Koneksi terlalu lama. Coba lagi. (Menampilkan berita lokal.)',
      );
    } catch (_) {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        kind: NewsNoticeKind.httpError,
        notice:
            'Terjadi kendala jaringan. Menampilkan berita bisnis lokal sementara.',
      );
    } finally {
      if (_ownsClient) {
        _client.close();
      }
    }
  }

  static List<NewsArticle> _parseRssItems(String xmlBody) {
    final itemPattern = RegExp(r'<item\b[^>]*>([\s\S]*?)</item>');
    final articles = <NewsArticle>[];
    for (final match in itemPattern.allMatches(xmlBody).take(15)) {
      final block = match.group(1) ?? '';
      final url = _extractTag(block, 'link');
      final title = _cleanText(_extractTag(block, 'title'));
      if (url.isEmpty || title.isEmpty) continue;

      final rawDesc = _extractTag(block, 'description');
      final rawContent = _extractTag(block, 'content:encoded');
      final description = _cleanText(rawDesc);
      final content = _cleanText(rawContent);
      final pubDate = _parseRssDate(_extractTag(block, 'pubDate'));
      final imageUrl = _extractImageUrl(block, rawDesc);

      articles.add(
        NewsArticle(
          url: url.trim(),
          title: title,
          description: description.isNotEmpty
              ? description
              : 'Baca berita ekonomi ini selama 10 detik untuk klaim +50 Attack Buff.',
          sourceName: 'ANTARA Ekonomi',
          category: 'Ekonomi Indonesia',
          publishedAt: pubDate,
          imageUrl: imageUrl,
          content: content.isNotEmpty ? content : description,
        ),
      );
    }
    return articles;
  }

  static String _extractTag(String xml, String tagName) {
    final escaped = RegExp.escape(tagName);
    final match = RegExp(
      '<$escaped(?:\\s[^>]*)?>([\\s\\S]*?)</$escaped>',
    ).firstMatch(xml);
    if (match == null) return '';
    var value = (match.group(1) ?? '').trim();
    final cdata = RegExp(r'^<!\[CDATA\[([\s\S]*?)\]\]>$').firstMatch(value);
    if (cdata != null) {
      value = (cdata.group(1) ?? '').trim();
    }
    return value;
  }

  static String? _extractImageUrl(String itemXml, String rawDesc) {
    final media = RegExp(
      r'<(?:media:content|enclosure)\b[^>]*\burl="([^"]+)"',
    ).firstMatch(itemXml);
    if (media != null) return media.group(1);

    final img = RegExp(r'<img\b[^>]*\bsrc="([^"]+)"').firstMatch(rawDesc);
    return img?.group(1);
  }

  static String _cleanText(String raw) {
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static DateTime _parseRssDate(String raw) {
    final match = RegExp(
      r'^[A-Za-z]{3},\s+(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})\s+([+-]\d{4}|GMT|UTC)$',
    ).firstMatch(raw.trim());
    if (match == null) return DateTime.now();

    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    final month = months[match.group(2)];
    if (month == null) return DateTime.now();

    final utc = DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
    );
    final tz = match.group(7)!;
    if (tz == 'GMT' || tz == 'UTC') return utc.toLocal();

    final sign = tz.startsWith('-') ? -1 : 1;
    final hours = int.parse(tz.substring(1, 3));
    final mins = int.parse(tz.substring(3, 5));
    final offset = Duration(hours: hours, minutes: mins) * sign;
    return utc.subtract(offset).toLocal();
  }

  List<NewsArticle> _dummyIndonesianNews() {
    final now = DateTime.now();
    return [
      NewsArticle(
        url: 'https://finquest.local/news/dana-darurat-mahasiswa',
        title: 'Strategi 50/30/20: Cara Praktis Mahasiswa Siapkan Dana Darurat',
        description:
            'Mengalokasikan minimal 20% uang saku sejak awal bulan membantu menghindari utang konsumtif saat kebutuhan mendadak muncul.',
        sourceName: 'FinQuest Bisnis',
        category: 'Literasi Finansial',
        publishedAt: now.subtract(const Duration(hours: 2)),
        content:
            'Mengelola keuangan di usia 18–25 tahun dimulai dari mencatat pengeluaran kecil setiap hari. Kebiasaan membeli kopi kekinian atau ongkos kirim berulang sering kali tidak terasa hingga saldo menipis. Dengan menetapkan batas anggaran harian per kategori, Anda dapat mengendalikan pengeluaran tanpa merasa tertekan dan tetap menyisihkan dana darurat minimal 3 kali pengeluaran bulanan.',
      ),
      NewsArticle(
        url: 'https://finquest.local/news/jebakan-belanja-impulsif',
        title: 'Waspada Diskon Flash Sale: Trik Menunda 24 Jam Sebelum Checkout',
        description:
            'Aturan tunggu 24 jam terbukti menekan belanja impulsif hingga 60% pada pembeli muda di e-commerce.',
        sourceName: 'Ekonomi Muda',
        category: 'Belanja Bijak',
        publishedAt: now.subtract(const Duration(hours: 5)),
        content:
            'Promo tanggal kembar dan gratis ongkir kerap memicu keputusan belanja emosional. Sebelum menekan tombol bayar, tanyakan apakah barang tersebut benar-benar dibutuhkan dalam 30 hari ke depan. Menunggu 24 jam memberi waktu bagi logika finansial untuk menilai ulang prioritas anggaran Anda.',
      ),
      NewsArticle(
        url: 'https://finquest.local/news/reksadana-pasar-uang-pemula',
        title: 'Mengenal Instrumen Likuid Risiko Rendah untuk Tabungan Jangka Pendek',
        description:
            'Memisahkan rekening tabungan dan dana jajan harian menjaga target finansial tetap aman dari terpakai tidak sengaja.',
        sourceName: 'Warta Finansial',
        category: 'Investasi Pemula',
        publishedAt: now.subtract(const Duration(hours: 9)),
        content:
            'Salah satu kesalahan umum penabung pemula adalah menggabungkan uang operasional harian dengan tabungan tujuan. Memisahkan keduanya, lalu menempatkan tabungan pada instrumen likuid berisiko rendah, membantu imbal hasil bertumbuh stabil sembari tetap mudah dicairkan saat dibutuhkan.',
      ),
      NewsArticle(
        url: 'https://finquest.local/news/inflasi-gaya-hidup-kopi',
        title: 'Fenomena Latte Factor: Dampak Pengeluaran Harian Kecil dalam Setahun',
        description:
            'Pengeluaran Rp 25.000 per hari untuk minuman kekinian setara lebih dari Rp 9 juta dalam satu tahun.',
        sourceName: 'FinQuest Bisnis',
        category: 'Gaya Hidup Hemat',
        publishedAt: now.subtract(const Duration(days: 1)),
        content:
            'Mengurangi frekuensi jajan minuman manis dari setiap hari menjadi dua kali seminggu bisa menghemat jutaan rupiah per tahun. Selisih tersebut dapat dialihkan untuk menaklukkan target tabungan yang lebih bermakna seperti dana sertifikasi, gawai kerja, atau modal usaha kecil.',
      ),
    ];
  }
}

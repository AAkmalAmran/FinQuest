import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/game_results.dart';
import '../models/news_article.dart';

class NewsService {
  static const String _newsApiKey = String.fromEnvironment('NEWS_API_KEY');
  static const Duration _timeout = Duration(seconds: 10);

  Future<NewsFetchResult> fetchFinancialNews() async {
    if (_newsApiKey.trim().isEmpty) {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        notice:
            'Mode offline/preview: menampilkan berita bisnis pilihan lokal.',
      );
    }

    final uri = Uri.https('newsapi.org', '/v2/top-headlines', {
      'category': 'business',
      'country': 'us',
      'apiKey': _newsApiKey,
    });

    try {
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final rawList = body['articles'] as List<dynamic>? ?? const [];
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
            notice:
                'Belum ada berita terbaru dari server. Menampilkan berita lokal.',
          );
        }
        return NewsFetchResult(articles: articles, isFallback: false);
      }

      final errorNotice = switch (response.statusCode) {
        401 =>
          'API key tidak valid, beralih ke berita bisnis lokal sementara.',
        429 => 'Kuota NewsAPI hari ini habis, menampilkan berita lokal.',
        _ =>
          'Gagal memuat berita online (${response.statusCode}), menampilkan berita lokal.',
      };
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        notice: errorNotice,
      );
    } on SocketException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        notice:
            'Sedang offline. Menampilkan berita bisnis lokal agar Misi Harian tetap bisa dijalankan.',
      );
    } on TimeoutException {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        notice:
            'Koneksi terlalu lama. Menampilkan berita bisnis lokal sementara.',
      );
    } catch (_) {
      return NewsFetchResult(
        articles: _dummyIndonesianNews(),
        isFallback: true,
        notice:
            'Terjadi kendala jaringan. Menampilkan berita bisnis lokal sementara.',
      );
    }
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

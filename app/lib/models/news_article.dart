class NewsArticle {
  const NewsArticle({
    required this.url,
    required this.title,
    required this.description,
    required this.sourceName,
    required this.publishedAt,
    this.category = 'Literasi Finansial',
    this.imageUrl,
    this.content,
  });

  factory NewsArticle.fromNewsApi(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;
    final rawDate = json['publishedAt'] as String?;
    return NewsArticle(
      url: (json['url'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Berita Finansial',
      description: (json['description'] as String?) ??
          'Baca artikel bisnis ini selama 10 detik untuk mendapatkan buff serangan.',
      sourceName: (source?['name'] as String?) ?? 'Berita Bisnis',
      publishedAt: rawDate != null
          ? (DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now())
          : DateTime.now(),
      category: 'Berita Bisnis',
      imageUrl: json['urlToImage'] as String?,
      content: json['content'] as String?,
    );
  }

  final String url;
  final String title;
  final String description;
  final String sourceName;
  final DateTime publishedAt;
  final String category;
  final String? imageUrl;
  final String? content;
}

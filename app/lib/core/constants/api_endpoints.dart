/// API base URLs, external endpoints, and compile-time keys injected via `--dart-define`.
class ApiEndpoints {
  ApiEndpoints._();

  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String newsApiKey = String.fromEnvironment('NEWS_API_KEY');
  static const String newsHost = 'newsapi.org';
  static const String newsTopHeadlinesPath = '/v2/top-headlines';

  /// Public open RSS feed used when no NewsAPI key is configured.
  static final Uri freeRssEconomyFeed = Uri.parse(
    'https://www.antaranews.com/rss/ekonomi.xml',
  );

  /// Builds the NewsAPI business top-headlines request URI for Quest Mode.
  static Uri newsTopHeadlines({
    required String apiKey,
    String category = 'business',
    String country = 'us',
  }) {
    return Uri.https(newsHost, newsTopHeadlinesPath, {
      'category': category,
      'country': country,
      'apiKey': apiKey,
    });
  }
}

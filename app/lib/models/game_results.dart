import 'news_article.dart';

class SavingResult {
  const SavingResult({
    required this.damageDealt,
    required this.goldEarned,
    required this.expEarned,
    required this.heroHpRestored,
    required this.leveledUp,
    required this.newLevel,
    required this.defeatedMonsterName,
    required this.adventureCompleted,
  });

  final int damageDealt;
  final int goldEarned;
  final int expEarned;
  final int heroHpRestored;
  final bool leveledUp;
  final int newLevel;
  final String? defeatedMonsterName;
  final bool adventureCompleted;
}

class ExpenseResult {
  const ExpenseResult({
    required this.overageAmount,
    required this.hpLost,
    required this.monsterHealed,
    required this.leveledDown,
    required this.newLevel,
  });

  final int overageAmount;
  final int hpLost;
  final int monsterHealed;
  final bool leveledDown;
  final int newLevel;
}

class ArticleClaimResult {
  const ArticleClaimResult({
    required this.success,
    required this.message,
    this.buffAdded = 0,
  });

  final bool success;
  final String message;
  final int buffAdded;
}

class PurchaseResult {
  const PurchaseResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class MockUserSession {
  const MockUserSession({
    required this.id,
    required this.displayName,
    required this.email,
  });

  final int id;
  final String displayName;
  final String email;
}

class NewsFetchResult {
  const NewsFetchResult({
    required this.articles,
    required this.isFallback,
    this.notice,
  });

  final List<NewsArticle> articles;
  final bool isFallback;
  final String? notice;
}

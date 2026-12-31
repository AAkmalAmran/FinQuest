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

/// Daily treasure chest rarity. [chancePercent] values must total 100.
enum ChestTier {
  common('Peti Biasa', chancePercent: 60, gold: 20, exp: 20),
  rare('Peti Langka', chancePercent: 30, gold: 40, exp: 30),
  epic('Peti Epik', chancePercent: 10, gold: 80, exp: 50);

  const ChestTier(
    this.label, {
    required this.chancePercent,
    required this.gold,
    required this.exp,
  });

  final String label;
  final int chancePercent;
  final int gold;
  final int exp;
}

/// How a Tebas Godaan round ended.
enum SlashOutcome { victory, timeUp, broke, exhausted }

/// Tebas Godaan performance rank with its daily Gold bonus.
enum SlashRank {
  s('S', 30),
  a('A', 20),
  b('B', 15),
  c('C', 10);

  const SlashRank(this.label, this.gold);

  final String label;
  final int gold;
}

class ArticleClaimResult {
  const ArticleClaimResult({
    required this.success,
    required this.message,
    this.buffAdded = 0,
    this.goldEarned = 0,
    this.expEarned = 0,
    this.chestTier,
    this.streakDays = 0,
    this.streakBonusGold = 0,
    this.leveledUp = false,
    this.newLevel = 1,
  });

  final bool success;
  final String message;
  final int buffAdded;

  /// Total Gold granted, including the chest and streak bonus.
  final int goldEarned;

  /// Total EXP granted, including the chest.
  final int expEarned;

  /// Opened chest, or null when this claim did not complete the daily quest.
  final ChestTier? chestTier;
  final int streakDays;
  final int streakBonusGold;
  final bool leveledUp;
  final int newLevel;
}

class PurchaseResult {
  const PurchaseResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

enum NewsNoticeKind {
  none,
  missingApiKey,
  unauthorized,
  rateLimited,
  offline,
  timeout,
  empty,
  httpError,
}

class NewsFetchResult {
  const NewsFetchResult({
    required this.articles,
    required this.isFallback,
    this.notice,
    this.kind = NewsNoticeKind.none,
  });

  final List<NewsArticle> articles;
  final bool isFallback;
  final String? notice;
  final NewsNoticeKind kind;
}

import 'dart:math';

class GameRules {
  static const int defaultMaxHp = 100;
  static const int defeatGoldBonus = 50;
  static const int defeatExpBonus = 50;
  static const int dailyRegenHp = 25;
  static const int minBudgetLimit = 1000;
  static const int maxDescriptionLength = 100;

  static const int maxQuestClaimsPerDay = 3;
  static const int questBuffPerArticle = 50;
  static const int maxAttackBuff = 150;
  static const int maxShieldPercent = 75;
  static const int questCountdownSeconds = 10;

  static int calculateSavingBaseDamage(int amount) {
    if (amount <= 0) return 0;
    return max(1, amount ~/ 1000);
  }

  static int calculateSavingDamage({
    required int amount,
    required int attackBuff,
    required bool isAdventureComplete,
    int equipmentBonusAtk = 0,
  }) {
    if (isAdventureComplete || amount <= 0) return 0;
    return calculateSavingBaseDamage(amount) + attackBuff + equipmentBonusAtk;
  }

  static int calculateSavingGold(int amount) {
    if (amount <= 0) return 0;
    return amount ~/ 1000;
  }

  static int calculateSavingExp(int amount) {
    if (amount <= 0) return 0;
    return 10 + (amount ~/ 5000);
  }

  static int calculateSavingHeroHeal(int amount) {
    if (amount <= 0) return 0;
    return max(1, amount ~/ 5000);
  }

  static int levelFromExp(int exp) {
    if (exp <= 0) return 1;
    return 1 + (exp ~/ 100);
  }

  static int newOverage({
    required int limit,
    required int spentBefore,
    required int amount,
  }) {
    if (amount <= 0) return 0;
    final overageAfter = max(0, spentBefore + amount - limit);
    final overageBefore = max(0, spentBefore - limit);
    return overageAfter - overageBefore;
  }

  static int calculateOverageHpLost(int overage) {
    if (overage <= 0) return 0;
    return max(1, overage ~/ 1000);
  }

  static int calculateShieldedHpLost({
    required int rawHpLost,
    required int shieldPercent,
  }) {
    if (rawHpLost <= 0) return 0;
    final clampedShield = shieldPercent.clamp(0, maxShieldPercent);
    return max(1, (rawHpLost * (100 - clampedShield) / 100).round());
  }

  static int calculateMonsterHeal({
    required int overage,
    required bool isAdventureComplete,
  }) {
    if (isAdventureComplete || overage <= 0) return 0;
    return max(1, overage ~/ 2000);
  }

  static ({int level, int exp, int hp, bool leveledDown}) applyHeroDamage({
    required int level,
    required int exp,
    required int hp,
    required int maxHp,
    required int damage,
  }) {
    final nextHp = hp - damage;
    if (nextHp > 0) {
      return (level: level, exp: exp, hp: nextHp, leveledDown: false);
    }
    if (level > 1) {
      final newLevel = level - 1;
      return (
        level: newLevel,
        exp: (newLevel - 1) * 100,
        hp: maxHp,
        leveledDown: true,
      );
    }
    return (
      level: 1,
      exp: 0,
      hp: maxHp,
      leveledDown: true,
    );
  }

  static int calculateDailyRegen({
    required String lastRegenDate,
    required String todayDateKey,
    required int currentHp,
    required int maxHp,
  }) {
    final lastDate = DateTime.tryParse(lastRegenDate);
    final todayDate = DateTime.tryParse(todayDateKey);
    if (lastDate == null || todayDate == null) return currentHp;

    final lastUtc = DateTime.utc(lastDate.year, lastDate.month, lastDate.day);
    final todayUtc =
        DateTime.utc(todayDate.year, todayDate.month, todayDate.day);
    final elapsedDays = todayUtc.difference(lastUtc).inDays;

    if (elapsedDays <= 0) {
      return currentHp;
    }
    return min(maxHp, currentHp + (elapsedDays * dailyRegenHp));
  }

  static double financialHealthRatio(int totalSaving, int totalExpense) {
    final total = totalSaving + totalExpense;
    if (total <= 0) return 1.0;
    return totalSaving / total;
  }

  static String financialHealthLabel(int totalSaving, int totalExpense) {
    final total = totalSaving + totalExpense;
    if (total <= 0) return 'Sehat';
    final ratio = totalSaving / total;
    if (ratio >= 0.70) return 'Sehat';
    if (ratio >= 0.40) return 'Waspada';
    return 'Boros';
  }
}

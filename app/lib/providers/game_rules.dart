import 'dart:math';

import '../models/game_results.dart';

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
  static const int questExpPerArticle = 10;
  static const int questFullBuffGold = 15;
  static const int firstStreakMilestone = 3;
  static const int firstStreakBonusGold = 30;
  static const int weeklyStreakBonusGold = 75;

  // Tebas Godaan mini-game.
  static const int slashDurationMs = 60000;
  static const int slashPhaseCount = 3;
  static const List<int> slashCardLimitMs = [5000, 4000, 2800];
  static const int slashMonsterHp = 240;
  static const int slashMonsterHeal = 20;
  static const int slashHeroHp = 100;
  static const int slashNeedDamage = 20;
  static const int slashMissDamage = 5;
  static const int slashWallet = 250000;
  static const int slashComboThreshold = 5;
  static const int slashMinCorrectForReward = 5;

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

  /// Attack buff gained by one article claim, limited by [maxAttackBuff].
  static int questBuffGain(int currentBuff) {
    return min(questBuffPerArticle, max(0, maxAttackBuff - currentBuff));
  }

  /// Consecutive claim days ending today, or yesterday when today is unclaimed.
  static int questStreak(Set<String> dateKeys, String todayDateKey) {
    final today = DateTime.tryParse(todayDateKey);
    if (today == null) return 0;
    // Calendar arithmetic on UTC dates is immune to daylight saving shifts.
    var cursor = DateTime.utc(today.year, today.month, today.day);
    if (!dateKeys.contains(_utcDateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (dateKeys.contains(_utcDateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String _utcDateKey(DateTime date) =>
      date.toIso8601String().substring(0, 10);

  /// Gold granted on the first claim of the day that reaches [streak] days.
  static int streakBonusGold(int streak) {
    if (streak <= 0) return 0;
    if (streak == firstStreakMilestone) return firstStreakBonusGold;
    return streak % 7 == 0 ? weeklyStreakBonusGold : 0;
  }

  /// Next streak length after [streak] that grants a bonus.
  static int nextStreakMilestone(int streak) {
    if (streak < firstStreakMilestone) return firstStreakMilestone;
    return (streak ~/ 7 + 1) * 7;
  }

  /// Maps a uniform [roll] in 0-99 to a chest tier by cumulative chance.
  static ChestTier chestTierForRoll(int roll) {
    var threshold = 0;
    for (final tier in ChestTier.values) {
      threshold += tier.chancePercent;
      if (roll < threshold) return tier;
    }
    return ChestTier.values.last;
  }

  static int slashPhaseAt(int elapsedMs) {
    const phaseMs = slashDurationMs ~/ slashPhaseCount;
    return (elapsedMs ~/ phaseMs).clamp(0, slashPhaseCount - 1);
  }

  static int slashComboMultiplier(int combo) =>
      combo >= slashComboThreshold ? 2 : 1;

  static int slashDamage(int combo) => 10 * slashComboMultiplier(combo);

  static int slashScore(int combo) => 100 * slashComboMultiplier(combo);

  static SlashRank slashRank({
    required SlashOutcome outcome,
    required int correct,
    required int mistakes,
    required int monsterHp,
  }) {
    return switch (outcome) {
      SlashOutcome.victory => mistakes <= 1 ? SlashRank.s : SlashRank.a,
      SlashOutcome.timeUp when correct > mistakes => SlashRank.b,
      // A near win with 80% accuracy still earns B; blind slashing does not.
      SlashOutcome.broke || SlashOutcome.exhausted
          when monsterHp * 2 <= slashMonsterHp && correct >= mistakes * 4 =>
        SlashRank.b,
      _ => SlashRank.c,
    };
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

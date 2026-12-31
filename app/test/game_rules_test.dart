import 'package:finquest/models/game_results.dart';
import 'package:finquest/providers/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameRules saving & attack', () {
    test('calculates saving damage with attack buff, equipment bonus, and zero after completion', () {
      expect(
        GameRules.calculateSavingDamage(
          amount: 25000,
          attackBuff: 50,
          equipmentBonusAtk: 25,
          isAdventureComplete: false,
        ),
        100,
      );
      expect(
        GameRules.calculateSavingDamage(
          amount: 500,
          attackBuff: 0,
          isAdventureComplete: false,
        ),
        1,
      );
      expect(
        GameRules.calculateSavingDamage(
          amount: 50000,
          attackBuff: 100,
          equipmentBonusAtk: 50,
          isAdventureComplete: true,
        ),
        0,
      );
    });

    test('shieldPercent mitigates overspend HP loss with minimum 1 HP', () {
      expect(
        GameRules.calculateShieldedHpLost(rawHpLost: 20, shieldPercent: 25),
        15,
      );
      expect(
        GameRules.calculateShieldedHpLost(rawHpLost: 1, shieldPercent: 75),
        1,
      );
      expect(
        GameRules.calculateShieldedHpLost(rawHpLost: 0, shieldPercent: 50),
        0,
      );
    });

    test('calculates gold, exp, heal, and level correctly', () {
      expect(GameRules.calculateSavingGold(50000), 50);
      expect(GameRules.calculateSavingExp(25000), 15);
      expect(GameRules.calculateSavingHeroHeal(25000), 5);
      expect(GameRules.levelFromExp(0), 1);
      expect(GameRules.levelFromExp(240), 3);
    });
  });

  group('GameRules overage & level-down', () {
    test('newOverage triggers only for newly exceeded amount', () {
      expect(
        GameRules.newOverage(limit: 50000, spentBefore: 20000, amount: 30000),
        0,
      );
      expect(
        GameRules.newOverage(limit: 50000, spentBefore: 30000, amount: 35000),
        15000,
      );
      expect(
        GameRules.newOverage(limit: 50000, spentBefore: 60000, amount: 10000),
        10000,
      );
    });

    test('applyHeroDamage levels down when HP <= 0 and floors at level 1', () {
      final levelDownFrom3 = GameRules.applyHeroDamage(
        level: 3,
        exp: 240,
        hp: 20,
        maxHp: 100,
        damage: 25,
      );
      expect(levelDownFrom3.leveledDown, true);
      expect(levelDownFrom3.level, 2);
      expect(levelDownFrom3.exp, 100);
      expect(levelDownFrom3.hp, 100);

      final levelDownFrom1 = GameRules.applyHeroDamage(
        level: 1,
        exp: 60,
        hp: 10,
        maxHp: 100,
        damage: 15,
      );
      expect(levelDownFrom1.leveledDown, true);
      expect(levelDownFrom1.level, 1);
      expect(levelDownFrom1.exp, 0);
      expect(levelDownFrom1.hp, 100);
    });
  });

  group('GameRules rollover & health ratio', () {
    test('regenerates +25 HP per elapsed day, caps at maxHp, and ignores backward or invalid dates', () {
      expect(
        GameRules.calculateDailyRegen(
          lastRegenDate: '2026-11-25',
          todayDateKey: '2026-11-27',
          currentHp: 40,
          maxHp: 100,
        ),
        90,
      );
      expect(
        GameRules.calculateDailyRegen(
          lastRegenDate: '2026-11-25',
          todayDateKey: '2026-11-30',
          currentHp: 40,
          maxHp: 100,
        ),
        100,
      );
      expect(
        GameRules.calculateDailyRegen(
          lastRegenDate: '2026-11-25',
          todayDateKey: '2026-11-20',
          currentHp: 40,
          maxHp: 100,
        ),
        40,
      );
      expect(
        GameRules.calculateDailyRegen(
          lastRegenDate: 'invalid-date',
          todayDateKey: '2026-11-27',
          currentHp: 40,
          maxHp: 100,
        ),
        40,
      );
    });

    test('questStreak counts consecutive days and survives an unclaimed today', () {
      expect(GameRules.questStreak({}, '2026-12-30'), 0);
      expect(GameRules.questStreak({'2026-12-30'}, '2026-12-30'), 1);
      expect(
        GameRules.questStreak(
          {'2026-12-28', '2026-12-29', '2026-12-30'},
          '2026-12-30',
        ),
        3,
      );
      // Today is not claimed yet, so yesterday's streak is still alive.
      expect(
        GameRules.questStreak({'2026-12-28', '2026-12-29'}, '2026-12-30'),
        2,
      );
      // A missed day resets the streak.
      expect(
        GameRules.questStreak({'2026-12-27', '2026-12-28'}, '2026-12-30'),
        0,
      );
      expect(
        GameRules.questStreak({'2026-12-28', '2026-12-30'}, '2026-12-30'),
        1,
      );
      // Month and leap-day boundaries.
      expect(
        GameRules.questStreak(
          {'2028-02-28', '2028-02-29', '2028-03-01'},
          '2028-03-01',
        ),
        3,
      );
      // Future dates from a changed device clock are ignored.
      expect(
        GameRules.questStreak({'2026-12-30', '2026-12-31'}, '2026-12-30'),
        1,
      );
      expect(GameRules.questStreak({'2026-12-30'}, 'invalid'), 0);
    });

    test('streak bonus and next milestone follow day 3 then every 7 days', () {
      const bonuses = {0: 0, 1: 0, 2: 0, 3: 30, 4: 0, 6: 0, 7: 75, 8: 0, 14: 75};
      bonuses.forEach((streak, gold) {
        expect(GameRules.streakBonusGold(streak), gold, reason: 'day $streak');
      });
      const milestones = {0: 3, 2: 3, 3: 7, 6: 7, 7: 14, 14: 21};
      milestones.forEach((streak, next) {
        expect(GameRules.nextStreakMilestone(streak), next);
      });
    });

    test('chest tiers cover every roll and buff gain respects the cap', () {
      final total = ChestTier.values.fold(0, (sum, t) => sum + t.chancePercent);
      expect(total, 100);
      expect(GameRules.chestTierForRoll(0), ChestTier.common);
      expect(GameRules.chestTierForRoll(59), ChestTier.common);
      expect(GameRules.chestTierForRoll(60), ChestTier.rare);
      expect(GameRules.chestTierForRoll(89), ChestTier.rare);
      expect(GameRules.chestTierForRoll(90), ChestTier.epic);
      expect(GameRules.chestTierForRoll(99), ChestTier.epic);

      expect(GameRules.questBuffGain(0), 50);
      expect(GameRules.questBuffGain(120), 30);
      expect(GameRules.questBuffGain(150), 0);
    });

    test('financial health ratio and labels follow thresholds', () {
      expect(GameRules.financialHealthRatio(0, 0), 1.0);
      expect(GameRules.financialHealthLabel(0, 0), 'Sehat');
      expect(GameRules.financialHealthLabel(70000, 30000), 'Sehat');
      expect(GameRules.financialHealthLabel(40000, 60000), 'Waspada');
      expect(GameRules.financialHealthLabel(50000, 50000), 'Waspada');
      expect(GameRules.financialHealthLabel(39000, 61000), 'Boros');
      expect(GameRules.financialHealthLabel(20000, 80000), 'Boros');
    });
  });
}

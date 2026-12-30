import 'package:finquest/models/budget.dart';
import 'package:finquest/models/equipment_item.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/models/monster.dart';
import 'package:finquest/models/news_article.dart';
import 'package:finquest/providers/game_rules.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/services/database_helper.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

GameStore _createStore({FakeDatabaseHelper? db}) {
  return GameStore(
    databaseHelper: db ?? FakeDatabaseHelper(),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
}

void main() {
  group('GameStore initialization & daily rollover', () {
    test('init loads seeded state and regenerates HP on elapsed day', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 2));
      final fakeDb = FakeDatabaseHelper(
        initialGameState: GameState.initial(dateKey(yesterday)).copyWith(hp: 30),
      );
      final store = _createStore(db: fakeDb);

      await store.init();

      expect(store.isLoading, false);
      expect(store.errorMessage, isNull);
      expect(store.gameState.hp, 80);
      expect(store.gameState.lastRegenDate, todayKey());
      expect(store.monsters.length, 3);
    });
  });

  group('GameStore saving, monster progression & revive', () {
    test('rejects amount <= 0 for recordSaving and recordExpense', () async {
      final store = _createStore();
      await store.init();

      await expectLater(
        () => store.recordSaving(amount: 0, description: 'Nol'),
        throwsArgumentError,
      );
      await expectLater(
        () => store.recordSaving(amount: -5000, description: 'Negatif'),
        throwsArgumentError,
      );
      await expectLater(
        () => store.recordExpense(
          amount: 0,
          category: ExpenseCategory.food,
          description: 'Nol',
        ),
        throwsArgumentError,
      );
    });

    test('recordSaving consumes attackBuff, defeats monster, awards bonus, and revives previously defeated next monster', () async {
      final monsters = [
        DatabaseHelper.defaultMonsters[0].copyWith(currentHp: 50),
        // Simulate monster #2 previously defeated earlier via manual switching.
        DatabaseHelper.defaultMonsters[1].copyWith(currentHp: 0),
        DatabaseHelper.defaultMonsters[2],
      ];
      final fakeDb = FakeDatabaseHelper(
        initialGameState: GameState.initial(todayKey()).copyWith(
          attackBuff: 50,
          gold: 100,
          exp: 0,
        ),
        initialMonsters: monsters,
      );
      final store = _createStore(db: fakeDb);
      await store.init();

      final result = await store.recordSaving(
        amount: 25000,
        description: 'Menabung rutin',
      );

      // Starter gear grants +5 ATK (headgear_bandana), buff = 50 -> damage = 25 + 50 + 5 = 80
      expect(result.damageDealt, 80);
      expect(result.defeatedMonsterName, 'Monster Kopi Susu Mahal');
      expect(result.goldEarned, 25 + GameRules.defeatGoldBonus);
      expect(result.expEarned, 15 + GameRules.defeatExpBonus);
      expect(result.adventureCompleted, false);

      expect(store.gameState.attackBuff, 0);
      expect(store.gameState.currentMonsterId, 'belanja');
      expect(store.activeMonster.id, 'belanja');
      // Monster Belanja was revived from 0 HP back to full 800 HP.
      expect(store.activeMonster.currentHp, 800);
      expect(fakeDb.monsters[1].currentHp, 800);
    });

    test('defeating final monster completes adventure and restartAdventure revives all monsters', () async {
      final fakeDb = FakeDatabaseHelper(
        initialGameState: GameState.initial(todayKey()).copyWith(
          currentMonsterId: 'sushi',
          attackBuff: 100,
        ),
        initialMonsters: [
          DatabaseHelper.defaultMonsters[0].copyWith(currentHp: 0),
          DatabaseHelper.defaultMonsters[1].copyWith(currentHp: 0),
          DatabaseHelper.defaultMonsters[2].copyWith(currentHp: 40),
        ],
      );
      final store = _createStore(db: fakeDb);
      await store.init();

      final defeatResult = await store.recordSaving(
        amount: 10000,
        description: 'Menutup petualangan',
      );
      expect(defeatResult.adventureCompleted, true);
      expect(store.gameState.isAdventureComplete, true);

      // Saving after completion still grants gold/exp and keeps attackBuff intact.
      await store.claimArticle(
        NewsArticle(
          url: 'https://finquest.local/after-win',
          title: 'Tips Hemat',
          description: 'Desc',
          sourceName: 'FinQuest',
          publishedAt: DateTime(2026, 12, 17),
        ),
      );
      final postComplete = await store.recordSaving(
        amount: 10000,
        description: 'Tabungan lanjutan',
      );
      expect(postComplete.damageDealt, 0);
      expect(store.gameState.attackBuff, 50);

      await store.restartAdventure();
      expect(store.gameState.isAdventureComplete, false);
      expect(store.gameState.currentMonsterId, 'kopi');
      expect(store.monsters.every((Monster m) => m.currentHp == m.maxHp), true);
    });
  });

  group('GameStore expense overage, quest claim & equipment', () {
    test('overspending applies shield mitigation, heals monster, and triggers level-down at 0 HP', () async {
      final fakeDb = FakeDatabaseHelper(
        initialGameState: GameState.initial(todayKey()).copyWith(
          level: 2,
          exp: 150,
          hp: 5,
          maxHp: 100,
          // weapon_golden_blade grants 50% shieldPercent (in starter + weapon)
          equippedWeapon: 'weapon_golden_blade',
          ownedItems: const [
            'armor_tunic',
            'headgear_bandana',
            'weapon_wooden_shield',
            'weapon_golden_blade',
          ],
        ),
        initialMonsters: [
          DatabaseHelper.defaultMonsters[0].copyWith(currentHp: 200),
          DatabaseHelper.defaultMonsters[1],
          DatabaseHelper.defaultMonsters[2],
        ],
      );
      final store = _createStore(db: fakeDb);
      await store.init();

      // Food limit is 50000 -> spend 70000 => overage = 20000, raw HP lost = 20;
      // armor_tunic (5%) + weapon_golden_blade (15%) = 20% shield => 16 HP lost -> 5 - 16 <= 0 -> level down!
      final outcome = await store.recordExpense(
        amount: 70000,
        category: ExpenseCategory.food,
        description: 'Traktir makan',
      );

      expect(outcome.overageAmount, 20000);
      expect(outcome.hpLost, 16);
      expect(outcome.monsterHealed, 10);
      expect(outcome.leveledDown, true);
      expect(outcome.newLevel, 1);
      expect(store.gameState.level, 1);
      expect(store.gameState.hp, 100);
      expect(store.activeMonster.currentHp, 210);
    });

    test('claimArticle enforces duplicate prevention and max 3 claims per day', () async {
      final store = _createStore();
      await store.init();

      NewsArticle article(int i) => NewsArticle(
            url: 'https://finquest.local/news/$i',
            title: 'Berita $i',
            description: 'Ringkasan $i',
            sourceName: 'FinQuest',
            publishedAt: DateTime(2026, 12, 17),
          );

      final r1 = await store.claimArticle(article(1));
      expect(r1.success, true);
      expect(r1.buffAdded, 50);

      final dup = await store.claimArticle(article(1));
      expect(dup.success, false);

      expect((await store.claimArticle(article(2))).success, true);
      expect((await store.claimArticle(article(3))).success, true);
      expect(store.gameState.attackBuff, 150);

      final fourth = await store.claimArticle(article(4));
      expect(fourth.success, false);
    });

    test('purchaseEquipment deducts gold and boosts hero equipment stats', () async {
      final fakeDb = FakeDatabaseHelper(
        initialGameState: GameState.initial(todayKey()).copyWith(gold: 200),
      );
      final store = _createStore(db: fakeDb);
      await store.init();

      final sword = EquipmentCatalog.findById('weapon_coin_sword')!; // price 200, +25 ATK
      final golden = EquipmentCatalog.findById('armor_royal_gold')!; // price 700

      final failBuy = await store.purchaseEquipment(golden);
      expect(failBuy.success, false);

      final okBuy = await store.purchaseEquipment(sword);
      expect(okBuy.success, true);
      expect(store.gameState.gold, 0);
      expect(store.gameState.equippedWeapon, 'weapon_coin_sword');
      // headgear_bandana (+5) + weapon_coin_sword (+25) = 30
      expect(store.gameState.equipmentBonusAtk, 30);
    });

    test('edit, delete, and restore update totals without altering past battle rewards', () async {
      final store = _createStore();
      await store.init();

      await store.recordExpense(
        amount: 20000,
        category: ExpenseCategory.food,
        description: 'Makan siang',
      );
      final initialGold = store.gameState.gold;
      final initialHp = store.gameState.hp;
      final tx = store.transactions.first;

      await store.updateTransaction(
        tx.copyWith(amount: 60000, description: 'Makan malam'),
      );
      expect(store.totalExpense, 60000);
      expect(store.spentTodayFor(ExpenseCategory.food), 60000);
      // Non-retroactive: editing past transaction does not re-trigger overspend penalty.
      expect(store.gameState.hp, initialHp);
      expect(store.gameState.gold, initialGold);

      final editedTx = store.transactions.first;
      await store.deleteTransaction(editedTx);
      expect(store.transactions, isEmpty);
      expect(store.totalExpense, 0);
      expect(store.spentTodayFor(ExpenseCategory.food), 0);

      await store.restoreTransaction(editedTx);
      expect(store.transactions.length, 1);
      expect(store.totalExpense, 60000);
      expect(store.spentTodayFor(ExpenseCategory.food), 60000);
    });

    test('updateThemeMode persists locally and survives cloud restore', () async {
      final fakeDb = FakeDatabaseHelper();
      final syncApi = FakeSyncApiService();
      final store = GameStore(
        databaseHelper: fakeDb,
        notificationService: FakeNotificationService(),
        tokenStorage: FakeTokenStorage('valid-token'),
        authApiService: FakeAuthApiService(),
        syncApiService: syncApi,
      );
      await store.init();

      expect(store.themeMode, ThemeMode.system);
      expect(fakeDb.gameState.themeMode, 'system');

      await store.updateThemeMode(ThemeMode.dark);
      expect(store.themeMode, ThemeMode.dark);
      expect(fakeDb.gameState.themeMode, 'dark');

      await store.updateThemeMode(ThemeMode.light);
      expect(store.themeMode, ThemeMode.light);
      expect(fakeDb.gameState.themeMode, 'light');

      // Snapshot from server may carry no theme_mode or a different one.
      final snapshotState = GameState.initial(todayKey()).copyWith(
        heroName: 'Pulihan Cloud',
        gold: 999,
        themeMode: 'dark',
      );
      syncApi.payloadToRestore = {
        'schema_version': 2,
        'game_state': {
          ...snapshotState.toJson(),
          'theme_mode': 'dark',
        },
      };

      await store.restoreFromCloud();
      expect(store.gameState.heroName, 'Pulihan Cloud');
      expect(store.gameState.gold, 999);
      expect(store.themeMode, ThemeMode.light);
      expect(fakeDb.gameState.themeMode, 'light');
    });
  });
}

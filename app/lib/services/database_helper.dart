import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/budget.dart';
import '../models/claimed_article.dart';
import '../models/game_state.dart';
import '../models/monster.dart';
import '../models/transaction_item.dart';
import '../utils/formatters.dart';

class DatabaseHelper {
  DatabaseHelper({this.dbPathOverride});

  final String? dbPathOverride;
  Database? _db;

  static const String _dbName = 'finquest.db';
  static const int _dbVersion = 3;

  static const List<Monster> defaultMonsters = [
    Monster(
      id: 'kopi',
      name: 'Monster Kopi Susu Mahal',
      description: 'Suka menggoda beli kopi Rp 45.000 tiap sore!',
      maxHp: 300,
      currentHp: 300,
      assetImagePath: 'assets/images/monster/monster_kopi.png',
      sortOrder: 0,
    ),
    Monster(
      id: 'belanja',
      name: 'Monster Belanja Impulsif',
      description: 'Membisikkan diskon tanggal kembar setiap malam!',
      maxHp: 800,
      currentHp: 800,
      assetImagePath: 'assets/images/monster/monster_belanja.png',
      sortOrder: 1,
    ),
    Monster(
      id: 'sushi',
      name: 'Monster Sushi Mewah',
      description: 'Mengajak jajan all-you-can-eat di akhir pekan!',
      maxHp: 1500,
      currentHp: 1500,
      assetImagePath: 'assets/images/monster/monster_sushi.png',
      sortOrder: 2,
    ),
  ];

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final dbPath = dbPathOverride ?? p.join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _db!;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
          "ALTER TABLE monsters ADD COLUMN description TEXT NOT NULL DEFAULT ''",
        );
      } catch (_) {}
      for (final monster in defaultMonsters) {
        await db.update(
          'monsters',
          {'description': monster.description},
          where: 'id = ?',
          whereArgs: [monster.id],
        );
      }
    }
    if (oldVersion < 3) {
      try {
        await db.execute(
          "ALTER TABLE game_state ADD COLUMN theme_mode TEXT NOT NULL DEFAULT 'system'",
        );
      } catch (_) {}
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE monsters (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        max_hp INTEGER NOT NULL,
        current_hp INTEGER NOT NULL,
        asset_image_path TEXT NOT NULL,
        sort_order INTEGER NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE game_state (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        hero_name TEXT NOT NULL DEFAULT 'Pahlawan Hemat',
        gold INTEGER NOT NULL DEFAULT 0,
        exp INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        attack_buff INTEGER NOT NULL DEFAULT 0,
        hp INTEGER NOT NULL DEFAULT 100,
        max_hp INTEGER NOT NULL DEFAULT 100,
        current_monster_id TEXT NOT NULL DEFAULT 'kopi',
        is_adventure_complete INTEGER NOT NULL DEFAULT 0,
        last_regen_date TEXT NOT NULL,
        reminder_enabled INTEGER NOT NULL DEFAULT 0,
        equipped_hair TEXT,
        equipped_headgear TEXT DEFAULT 'headgear_bandana',
        equipped_armor TEXT DEFAULT 'armor_tunic',
        equipped_weapon TEXT DEFAULT 'weapon_wooden_shield',
        owned_items TEXT NOT NULL DEFAULT '["armor_tunic","headgear_bandana","weapon_wooden_shield"]',
        theme_mode TEXT NOT NULL DEFAULT 'system',
        FOREIGN KEY (current_monster_id) REFERENCES monsters(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        category TEXT PRIMARY KEY,
        daily_limit INTEGER NOT NULL CHECK (daily_limit >= 1000)
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        description TEXT NOT NULL,
        amount INTEGER NOT NULL CHECK (amount > 0),
        type TEXT NOT NULL CHECK (type IN ('saving', 'expense')),
        category TEXT,
        date TEXT NOT NULL,
        date_key TEXT NOT NULL,
        CHECK ((type = 'expense' AND category IS NOT NULL) OR (type = 'saving' AND category IS NULL)),
        FOREIGN KEY (category) REFERENCES budgets(category)
      )
    ''');

    await db.execute('''
      CREATE TABLE claimed_articles (
        url TEXT PRIMARY KEY,
        claimed_date TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_daily ON transactions(date_key, category)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_date ON transactions(date DESC)',
    );

    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    for (final monster in defaultMonsters) {
      await db.insert('monsters', monster.toDbMap());
    }
    for (final category in ExpenseCategory.values) {
      await db.insert('budgets', {
        'category': category.key,
        'daily_limit': category.defaultLimit,
      });
    }
    await db.insert('game_state', GameState.initial(todayKey()).toDbMap());
  }

  Future<GameState> loadGameState() async {
    final db = await database;
    final rows = await db.query('game_state', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      final initial = GameState.initial(todayKey());
      await db.insert('game_state', initial.toDbMap());
      return initial;
    }
    return GameState.fromMap(rows.first);
  }

  Future<List<Monster>> loadMonsters() async {
    final db = await database;
    final rows = await db.query('monsters', orderBy: 'sort_order ASC');
    return rows.map(Monster.fromMap).toList();
  }

  Future<List<Budget>> loadBudgets() async {
    final db = await database;
    final rows = await db.query('budgets');
    return rows.map(Budget.fromMap).toList();
  }

  Future<List<TransactionItem>> loadRecentTransactions({int limit = 100}) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC',
      limit: limit,
    );
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<List<ClaimedArticle>> loadClaimedArticles() async {
    final db = await database;
    final rows = await db.query('claimed_articles');
    return rows.map(ClaimedArticle.fromMap).toList();
  }

  Future<Map<ExpenseCategory, int>> loadTodaySpentByCategory(
    String targetDateKey,
  ) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT category, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE type = 'expense' AND date_key = ?
      GROUP BY category
      ''',
      [targetDateKey],
    );
    final result = <ExpenseCategory, int>{
      for (final category in ExpenseCategory.values) category: 0,
    };
    for (final row in rows) {
      final key = row['category'] as String?;
      if (key != null) {
        result[ExpenseCategory.fromKey(key)] =
            (row['total'] as num?)?.toInt() ?? 0;
      }
    }
    return result;
  }

  Future<({int totalSaving, int totalExpense})> loadTotals() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      GROUP BY type
    ''');
    var totalSaving = 0;
    var totalExpense = 0;
    for (final row in rows) {
      final type = row['type'] as String?;
      final total = (row['total'] as num?)?.toInt() ?? 0;
      if (type == 'saving') {
        totalSaving = total;
      } else if (type == 'expense') {
        totalExpense = total;
      }
    }
    return (totalSaving: totalSaving, totalExpense: totalExpense);
  }

  Future<void> saveGameState(GameState state) async {
    final db = await database;
    await db.update(
      'game_state',
      state.toDbMap(),
      where: 'id = 1',
    );
  }

  Future<void> resetMonsterHp(String monsterId, int maxHp) async {
    final db = await database;
    await db.update(
      'monsters',
      {'current_hp': maxHp},
      where: 'id = ?',
      whereArgs: [monsterId],
    );
  }

  Future<void> commitTransactionMutation({
    required GameState gameState,
    Monster? updatedMonster,
    List<Monster> extraMonsterUpdates = const [],
    required TransactionItem transaction,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('transactions', transaction.toDbMap());
      final monsterUpdates = <Monster>[...extraMonsterUpdates];
      if (updatedMonster != null) {
        monsterUpdates.insert(0, updatedMonster);
      }
      for (final monster in monsterUpdates) {
        await txn.update(
          'monsters',
          {'current_hp': monster.currentHp},
          where: 'id = ?',
          whereArgs: [monster.id],
        );
      }
      await txn.update(
        'game_state',
        gameState.toDbMap(),
        where: 'id = 1',
      );
    });
  }

  Future<void> restartAdventure(GameState resetState) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final monster in defaultMonsters) {
        await txn.update(
          'monsters',
          {'current_hp': monster.maxHp},
          where: 'id = ?',
          whereArgs: [monster.id],
        );
      }
      await txn.update(
        'game_state',
        resetState.toDbMap(),
        where: 'id = 1',
      );
    });
  }

  Future<void> updateTransaction(TransactionItem transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      transaction.toDbMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> restoreTransaction(TransactionItem transaction) async {
    final db = await database;
    await db.insert(
      'transactions',
      transaction.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> claimArticleAndUpdateBuff({
    required ClaimedArticle article,
    required GameState updatedState,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('claimed_articles', article.toDbMap());
      await txn.update(
        'game_state',
        updatedState.toDbMap(),
        where: 'id = 1',
      );
    });
  }

  Future<void> updateBudgets(List<Budget> budgets) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final budget in budgets) {
        await txn.update(
          'budgets',
          {'daily_limit': budget.dailyLimit},
          where: 'category = ?',
          whereArgs: [budget.category.key],
        );
      }
    });
  }

  Future<Map<String, dynamic>> exportSnapshot() async {
    final db = await database;
    final state = await loadGameState();
    final monsters = await loadMonsters();
    final budgets = await loadBudgets();
    final txRows = await db.query('transactions', orderBy: 'date DESC');
    final claimedRows = await db.query('claimed_articles');

    return {
      'schema_version': 2,
      'game_state': state.toJson(),
      'monsters': monsters.map((m) => m.toSyncJson()).toList(),
      'budgets': {
        for (final budget in budgets) budget.category.key: budget.dailyLimit,
      },
      'transactions': txRows,
      'claimed_articles': claimedRows,
    };
  }

  Future<void> importSnapshot(Map<String, dynamic> payload) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('claimed_articles');

      for (final monster in defaultMonsters) {
        await txn.insert(
          'monsters',
          monster.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final rawMonsters = payload['monsters'] as List<dynamic>? ?? const [];
      for (final item in rawMonsters) {
        if (item is Map<String, dynamic>) {
          final id = item['id'] as String?;
          final hp = (item['current_hp'] as num?)?.toInt();
          if (id != null && hp != null) {
            await txn.update(
              'monsters',
              {'current_hp': hp},
              where: 'id = ?',
              whereArgs: [id],
            );
          }
        }
      }

      final rawBudgets = payload['budgets'] as Map<String, dynamic>? ?? const {};
      for (final category in ExpenseCategory.values) {
        final limit =
            (rawBudgets[category.key] as num?)?.toInt() ?? category.defaultLimit;
        await txn.insert(
          'budgets',
          {
            'category': category.key,
            'daily_limit': limit < 1000 ? 1000 : limit,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final existingStateRows = await txn.query(
        'game_state',
        columns: const ['theme_mode'],
        where: 'id = 1',
        limit: 1,
      );
      final existingThemeMode = existingStateRows.isNotEmpty
          ? existingStateRows.first['theme_mode'] as String?
          : null;

      final rawState =
          payload['game_state'] as Map<String, dynamic>? ?? <String, dynamic>{};
      final normalizedStateMap = Map<String, dynamic>.from(rawState);
      normalizedStateMap.putIfAbsent('equipped_hair', () => null);
      normalizedStateMap.putIfAbsent(
        'equipped_headgear',
        () => 'headgear_bandana',
      );
      normalizedStateMap.putIfAbsent('equipped_armor', () => 'armor_tunic');
      normalizedStateMap.putIfAbsent(
        'equipped_weapon',
        () => 'weapon_wooden_shield',
      );
      normalizedStateMap.putIfAbsent(
        'owned_items',
        () => const [
          'armor_tunic',
          'headgear_bandana',
          'weapon_wooden_shield',
        ],
      );
      normalizedStateMap['theme_mode'] = existingThemeMode ?? 'system';
      final parsedState = GameState.fromMap(normalizedStateMap);
      await txn.insert(
        'game_state',
        parsedState.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final rawTransactions =
          payload['transactions'] as List<dynamic>? ?? const [];
      for (final row in rawTransactions) {
        if (row is Map<String, dynamic>) {
          final item = TransactionItem.fromMap(row);
          await txn.insert(
            'transactions',
            item.toDbMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      final rawClaimed =
          payload['claimed_articles'] as List<dynamic>? ?? const [];
      for (final row in rawClaimed) {
        if (row is Map<String, dynamic>) {
          final article = ClaimedArticle.fromMap(row);
          await txn.insert(
            'claimed_articles',
            article.toDbMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}

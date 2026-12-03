import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal([this._dbPathOverride]);

  factory DatabaseHelper.custom({String? dbPathOverride}) {
    return DatabaseHelper._internal(dbPathOverride);
  }

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'finquest.db';
  static const int _dbVersion = 1;

  static const String defaultEquippedHair = 'hair_default';
  static const List<String> defaultOwnedItems = <String>['hair_default'];

  static const List<Map<String, Object?>> defaultMonsters =
      <Map<String, Object?>>[
        <String, Object?>{
          'id': 'kopi',
          'name': 'Monster Kopi Susu Mahal',
          'max_hp': 300,
          'current_hp': 300,
          'asset_image_path': 'assets/images/monster_kopi.png',
          'sort_order': 0,
        },
        <String, Object?>{
          'id': 'belanja',
          'name': 'Monster Belanja Impulsif',
          'max_hp': 800,
          'current_hp': 800,
          'asset_image_path': 'assets/images/monster_belanja.png',
          'sort_order': 1,
        },
        <String, Object?>{
          'id': 'ongkir',
          'name': 'Monster Ongkir Makanan',
          'max_hp': 1500,
          'current_hp': 1500,
          'asset_image_path': 'assets/images/monster_ongkir.png',
          'sort_order': 2,
        },
      ];

  static const Map<String, int> defaultBudgets = <String, int>{
    'food': 50000,
    'transport': 20000,
    'entertainment': 30000,
    'shopping': 50000,
    'other': 30000,
  };

  final String? _dbPathOverride;
  Database? _database;

  Future<Database> get database async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final String dbPath =
        _dbPathOverride ?? p.join(await getDatabasesPath(), _dbName);
    _database = await openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE monsters (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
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
        equipped_hair TEXT DEFAULT 'hair_default',
        equipped_headgear TEXT,
        equipped_armor TEXT,
        equipped_weapon TEXT,
        owned_items TEXT NOT NULL DEFAULT '["hair_default"]',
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
    for (final Map<String, Object?> monster in defaultMonsters) {
      await db.insert('monsters', monster);
    }

    for (final MapEntry<String, int> entry in defaultBudgets.entries) {
      await db.insert('budgets', <String, Object?>{
        'category': entry.key,
        'daily_limit': entry.value,
      });
    }

    await db.insert('game_state', <String, Object?>{
      'id': 1,
      'hero_name': 'Pahlawan Hemat',
      'gold': 0,
      'exp': 0,
      'level': 1,
      'attack_buff': 0,
      'hp': 100,
      'max_hp': 100,
      'current_monster_id': 'kopi',
      'is_adventure_complete': 0,
      'last_regen_date': _todayKey(),
      'reminder_enabled': 0,
      'equipped_hair': defaultEquippedHair,
      'equipped_headgear': null,
      'equipped_armor': null,
      'equipped_weapon': null,
      'owned_items': jsonEncode(defaultOwnedItems),
    });
  }

  static String _todayKey() {
    final DateTime now = DateTime.now();
    final String month = now.month.toString().padLeft(2, '0');
    final String day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  Future<T> runInTransaction<T>(
    Future<T> Function(Transaction txn) action,
  ) async {
    final Database db = await database;
    return db.transaction(action);
  }

  Future<Map<String, Object?>?> getGameState({DatabaseExecutor? executor}) async {
    final DatabaseExecutor db = executor ?? await database;
    final List<Map<String, Object?>> rows = await db.query(
      'game_state',
      where: 'id = ?',
      whereArgs: <Object?>[1],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> updateGameState(
    Map<String, Object?> values, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.update(
      'game_state',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[1],
    );
  }

  Future<List<Map<String, Object?>>> getMonsters({
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.query('monsters', orderBy: 'sort_order ASC');
  }

  Future<int> updateMonsterHp(
    String monsterId,
    int currentHp, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.update(
      'monsters',
      <String, Object?>{'current_hp': currentHp},
      where: 'id = ?',
      whereArgs: <Object?>[monsterId],
    );
  }

  Future<void> resetMonsters({DatabaseExecutor? executor}) async {
    final DatabaseExecutor db = executor ?? await database;
    for (final Map<String, Object?> monster in defaultMonsters) {
      await db.update(
        'monsters',
        <String, Object?>{'current_hp': monster['max_hp']},
        where: 'id = ?',
        whereArgs: <Object?>[monster['id']],
      );
    }
  }

  Future<Map<String, int>> getBudgets({DatabaseExecutor? executor}) async {
    final DatabaseExecutor db = executor ?? await database;
    final List<Map<String, Object?>> rows = await db.query('budgets');
    final Map<String, int> result = <String, int>{};
    for (final Map<String, Object?> row in rows) {
      final String category = row['category']! as String;
      result[category] = (row['daily_limit']! as num).toInt();
    }
    return result;
  }

  Future<void> updateBudgets(
    Map<String, int> budgets, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    for (final MapEntry<String, int> entry in budgets.entries) {
      await db.update(
        'budgets',
        <String, Object?>{'daily_limit': entry.value},
        where: 'category = ?',
        whereArgs: <Object?>[entry.key],
      );
    }
  }

  Future<List<Map<String, Object?>>> getRecentTransactions({
    int limit = 100,
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.query(
      'transactions',
      orderBy: 'date DESC',
      limit: limit,
    );
  }

  Future<int> insertTransaction(
    Map<String, Object?> values, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.insert('transactions', values);
  }

  Future<int> updateTransaction(
    String id,
    Map<String, Object?> values, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.update(
      'transactions',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<int> deleteTransaction(
    String id, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<Map<String, int>> getDailySpentByCategory(
    String dateKey, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      '''
      SELECT category, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      WHERE date_key = ? AND type = 'expense' AND category IS NOT NULL
      GROUP BY category
      ''',
      <Object?>[dateKey],
    );

    final Map<String, int> totals = <String, int>{
      for (final String category in defaultBudgets.keys) category: 0,
    };
    for (final Map<String, Object?> row in rows) {
      final String? category = row['category'] as String?;
      if (category != null) {
        totals[category] = (row['total']! as num).toInt();
      }
    }
    return totals;
  }

  Future<Map<String, int>> getTransactionTotals({
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT type, COALESCE(SUM(amount), 0) AS total
      FROM transactions
      GROUP BY type
    ''');

    int totalSaving = 0;
    int totalExpense = 0;
    for (final Map<String, Object?> row in rows) {
      final String type = row['type']! as String;
      final int total = (row['total']! as num).toInt();
      if (type == 'saving') {
        totalSaving = total;
      } else if (type == 'expense') {
        totalExpense = total;
      }
    }
    return <String, int>{
      'total_saving': totalSaving,
      'total_expense': totalExpense,
    };
  }

  Future<List<Map<String, Object?>>> getClaimedArticles({
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.query('claimed_articles', orderBy: 'claimed_date DESC');
  }

  Future<int> insertClaimedArticle(
    String url,
    String claimedDate, {
    DatabaseExecutor? executor,
  }) async {
    final DatabaseExecutor db = executor ?? await database;
    return db.insert('claimed_articles', <String, Object?>{
      'url': url,
      'claimed_date': claimedDate,
    });
  }

  Future<Map<String, dynamic>> exportBackup() async {
    final Database db = await database;
    final Map<String, Object?>? gameStateRow = await getGameState(executor: db);
    if (gameStateRow == null) {
      throw StateError('Baris game_state tidak ditemukan di SQLite.');
    }

    final List<Map<String, Object?>> monsterRows = await getMonsters(
      executor: db,
    );
    final Map<String, int> budgetsMap = await getBudgets(executor: db);
    final List<Map<String, Object?>> transactionRows = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    final List<Map<String, Object?>> claimedRows = await getClaimedArticles(
      executor: db,
    );

    final List<String> ownedItems = _decodeOwnedItems(
      gameStateRow['owned_items'],
    );

    return <String, dynamic>{
      'schema_version': 2,
      'game_state': <String, dynamic>{
        'hero_name': gameStateRow['hero_name'] as String,
        'gold': (gameStateRow['gold']! as num).toInt(),
        'exp': (gameStateRow['exp']! as num).toInt(),
        'level': (gameStateRow['level']! as num).toInt(),
        'attack_buff': (gameStateRow['attack_buff']! as num).toInt(),
        'hp': (gameStateRow['hp']! as num).toInt(),
        'max_hp': (gameStateRow['max_hp']! as num).toInt(),
        'current_monster_id': gameStateRow['current_monster_id'] as String,
        'is_adventure_complete':
            (gameStateRow['is_adventure_complete']! as num).toInt() == 1,
        'last_regen_date': gameStateRow['last_regen_date'] as String,
        'reminder_enabled':
            (gameStateRow['reminder_enabled']! as num).toInt() == 1,
        'equipped_hair': gameStateRow['equipped_hair'] as String?,
        'equipped_headgear': gameStateRow['equipped_headgear'] as String?,
        'equipped_armor': gameStateRow['equipped_armor'] as String?,
        'equipped_weapon': gameStateRow['equipped_weapon'] as String?,
        'owned_items': ownedItems,
      },
      'monsters': monsterRows
          .map(
            (Map<String, Object?> row) => <String, dynamic>{
              'id': row['id'] as String,
              'current_hp': (row['current_hp']! as num).toInt(),
            },
          )
          .toList(),
      'budgets': budgetsMap,
      'transactions': transactionRows
          .map(
            (Map<String, Object?> row) => <String, dynamic>{
              'id': row['id'] as String,
              'description': row['description'] as String,
              'amount': (row['amount']! as num).toInt(),
              'type': row['type'] as String,
              'category': row['category'] as String?,
              'date': row['date'] as String,
              'date_key': row['date_key'] as String,
            },
          )
          .toList(),
      'claimed_articles': claimedRows
          .map(
            (Map<String, Object?> row) => <String, dynamic>{
              'url': row['url'] as String,
              'claimed_date': row['claimed_date'] as String,
            },
          )
          .toList(),
    };
  }

  Future<void> importBackup(Map<String, dynamic> payload) async {
    final Object? rawGameState = payload['game_state'];
    final Object? rawMonsters = payload['monsters'];
    final Object? rawBudgets = payload['budgets'];
    final Object? rawTransactions = payload['transactions'];
    final Object? rawArticles = payload['claimed_articles'];

    if (rawGameState is! Map<String, dynamic> ||
        rawMonsters is! List<dynamic> ||
        rawBudgets is! Map<String, dynamic> ||
        rawTransactions is! List<dynamic> ||
        rawArticles is! List<dynamic>) {
      throw const FormatException('Format data cadangan tidak valid.');
    }

    final int schemaVersion = payload['schema_version'] is num
        ? (payload['schema_version'] as num).toInt()
        : 1;
    final bool isV1 = schemaVersion == 1;

    await runInTransaction<void>((Transaction txn) async {
      await txn.delete('transactions');
      await txn.delete('claimed_articles');

      for (final Object? item in rawMonsters) {
        if (item is Map<String, dynamic>) {
          final String monsterId = item['id'] as String;
          final int currentHp = (item['current_hp'] as num).toInt();
          await txn.update(
            'monsters',
            <String, Object?>{'current_hp': currentHp},
            where: 'id = ?',
            whereArgs: <Object?>[monsterId],
          );
        }
      }

      for (final String category in defaultBudgets.keys) {
        final Object? rawLimit = rawBudgets[category];
        if (rawLimit is num) {
          await txn.insert(
            'budgets',
            <String, Object?>{
              'category': category,
              'daily_limit': rawLimit.toInt(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      final String? equippedHair =
          isV1 && !rawGameState.containsKey('equipped_hair')
          ? defaultEquippedHair
          : rawGameState['equipped_hair'] as String?;
      final String? equippedHeadgear =
          isV1 && !rawGameState.containsKey('equipped_headgear')
          ? null
          : rawGameState['equipped_headgear'] as String?;
      final String? equippedArmor =
          isV1 && !rawGameState.containsKey('equipped_armor')
          ? null
          : rawGameState['equipped_armor'] as String?;
      final String? equippedWeapon =
          isV1 && !rawGameState.containsKey('equipped_weapon')
          ? null
          : rawGameState['equipped_weapon'] as String?;

      final List<String> ownedItems =
          isV1 && !rawGameState.containsKey('owned_items')
          ? defaultOwnedItems
          : _decodeOwnedItems(rawGameState['owned_items']);

      await txn.update(
        'game_state',
        <String, Object?>{
          'hero_name': rawGameState['hero_name'] as String,
          'gold': (rawGameState['gold'] as num).toInt(),
          'exp': (rawGameState['exp'] as num).toInt(),
          'level': (rawGameState['level'] as num).toInt(),
          'attack_buff': (rawGameState['attack_buff'] as num).toInt(),
          'hp': (rawGameState['hp'] as num).toInt(),
          'max_hp': (rawGameState['max_hp'] as num).toInt(),
          'current_monster_id': rawGameState['current_monster_id'] as String,
          'is_adventure_complete':
              _toSqliteBool(rawGameState['is_adventure_complete']),
          'last_regen_date': rawGameState['last_regen_date'] as String,
          'reminder_enabled': _toSqliteBool(rawGameState['reminder_enabled']),
          'equipped_hair': equippedHair,
          'equipped_headgear': equippedHeadgear,
          'equipped_armor': equippedArmor,
          'equipped_weapon': equippedWeapon,
          'owned_items': jsonEncode(ownedItems),
        },
        where: 'id = ?',
        whereArgs: <Object?>[1],
      );

      for (final Object? item in rawTransactions) {
        if (item is Map<String, dynamic>) {
          await txn.insert('transactions', <String, Object?>{
            'id': item['id'] as String,
            'description': item['description'] as String,
            'amount': (item['amount'] as num).toInt(),
            'type': item['type'] as String,
            'category': item['category'] as String?,
            'date': item['date'] as String,
            'date_key': item['date_key'] as String,
          });
        }
      }

      for (final Object? item in rawArticles) {
        if (item is Map<String, dynamic>) {
          await txn.insert('claimed_articles', <String, Object?>{
            'url': item['url'] as String,
            'claimed_date': item['claimed_date'] as String,
          });
        }
      }
    });
  }

  static int _toSqliteBool(Object? value) {
    if (value is bool) {
      return value ? 1 : 0;
    }
    if (value is num) {
      return value.toInt() == 1 ? 1 : 0;
    }
    return 0;
  }

  static List<String> _decodeOwnedItems(Object? raw) {
    if (raw is List<dynamic>) {
      return raw.whereType<String>().toList();
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is List<dynamic>) {
          return decoded.whereType<String>().toList();
        }
      } on FormatException {
        return List<String>.from(defaultOwnedItems);
      }
    }
    return List<String>.from(defaultOwnedItems);
  }

  Future<void> close() async {
    final Database? db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}

import 'package:finquest/models/budget.dart';
import 'package:finquest/models/claimed_article.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/models/monster.dart';
import 'package:finquest/models/transaction_item.dart';
import 'package:finquest/models/user_session.dart';
import 'package:finquest/models/wallet.dart';
import 'package:finquest/services/auth_api_service.dart';
import 'package:finquest/services/database_helper.dart';
import 'package:finquest/services/notification_service.dart';
import 'package:finquest/services/sync_api_service.dart';
import 'package:finquest/services/token_storage.dart';
import 'package:finquest/utils/formatters.dart';
import 'package:sqflite/sqflite.dart';

class FakeDatabaseHelper implements DatabaseHelper {
  FakeDatabaseHelper({
    GameState? initialGameState,
    List<Monster>? initialMonsters,
    List<Budget>? initialBudgets,
    List<Wallet>? initialWallets,
    List<TransactionItem>? initialTransactions,
    List<ClaimedArticle>? initialClaimedArticles,
  })  : gameState = initialGameState ?? GameState.initial(todayKey()),
        monsters = List<Monster>.from(
          initialMonsters ?? DatabaseHelper.defaultMonsters,
        ),
        budgets = List<Budget>.from(
          initialBudgets ??
              [
                for (final c in ExpenseCategory.values)
                  Budget(category: c, dailyLimit: c.defaultLimit),
              ],
        ),
        wallets = List<Wallet>.from(
          initialWallets ?? [Wallet.defaultWallet()],
        ),
        transactions = List<TransactionItem>.from(
          initialTransactions ?? const <TransactionItem>[],
        ),
        claimedArticles = List<ClaimedArticle>.from(
          initialClaimedArticles ?? const <ClaimedArticle>[],
        );

  GameState gameState;
  List<Monster> monsters;
  List<Budget> budgets;
  List<Wallet> wallets;
  List<TransactionItem> transactions;
  List<ClaimedArticle> claimedArticles;

  @override
  String? get dbPathOverride => null;

  @override
  Future<Database> get database => throw UnimplementedError(
        'FakeDatabaseHelper does not open a real sqflite Database.',
      );

  @override
  Future<GameState> loadGameState() async => gameState;

  @override
  Future<List<Monster>> loadMonsters() async {
    final copy = List<Monster>.from(monsters)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return copy;
  }

  @override
  Future<List<Budget>> loadBudgets() async => List<Budget>.from(budgets);

  @override
  Future<List<Wallet>> loadWallets() async {
    final copy = List<Wallet>.from(wallets)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (copy.isEmpty) {
      return [Wallet.defaultWallet()];
    }
    return copy;
  }

  @override
  Future<Map<String, int>> loadWalletBalances() async {
    final map = <String, int>{
      for (final wallet in wallets) wallet.id: wallet.initialBalance,
    };
    for (final tx in transactions) {
      if (!map.containsKey(tx.walletId)) continue;
      if (tx.type == TransactionType.saving) {
        map[tx.walletId] = map[tx.walletId]! + tx.amount;
      } else {
        map[tx.walletId] = map[tx.walletId]! - tx.amount;
      }
    }
    return map;
  }

  @override
  Future<void> insertWallet(Wallet wallet) async {
    wallets = [...wallets, wallet];
  }

  @override
  Future<void> updateWallet(Wallet wallet) async {
    wallets = [
      for (final w in wallets)
        if (w.id == wallet.id) wallet else w,
    ];
  }

  @override
  Future<void> deleteWallet(
    String walletId, {
    required String fallbackWalletId,
  }) async {
    transactions = [
      for (final tx in transactions)
        if (tx.walletId == walletId)
          tx.copyWith(walletId: fallbackWalletId)
        else
          tx,
    ];
    wallets = wallets.where((w) => w.id != walletId).toList();
  }

  @override
  Future<List<TransactionItem>> loadRecentTransactions({int limit = 100}) async {
    final copy = List<TransactionItem>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return copy.take(limit).toList();
  }

  @override
  Future<List<ClaimedArticle>> loadClaimedArticles() async =>
      List<ClaimedArticle>.from(claimedArticles);

  @override
  Future<Map<ExpenseCategory, int>> loadTodaySpentByCategory(
    String targetDateKey,
  ) async {
    final map = <ExpenseCategory, int>{
      for (final category in ExpenseCategory.values) category: 0,
    };
    for (final tx in transactions) {
      if (tx.type == TransactionType.expense &&
          tx.dateKey == targetDateKey &&
          tx.category != null) {
        map[tx.category!] = (map[tx.category!] ?? 0) + tx.amount;
      }
    }
    return map;
  }

  @override
  Future<({int totalSaving, int totalExpense})> loadTotals() async {
    var totalSaving = 0;
    var totalExpense = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.saving) {
        totalSaving += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }
    return (totalSaving: totalSaving, totalExpense: totalExpense);
  }

  @override
  Future<void> saveGameState(GameState state) async {
    gameState = state;
  }

  @override
  Future<void> resetMonsterHp(String monsterId, int maxHp) async {
    monsters = [
      for (final m in monsters)
        if (m.id == monsterId) m.copyWith(currentHp: maxHp) else m,
    ];
  }

  @override
  Future<void> commitTransactionMutation({
    required GameState gameState,
    Monster? updatedMonster,
    List<Monster> extraMonsterUpdates = const [],
    required TransactionItem transaction,
  }) async {
    transactions = [transaction, ...transactions];
    final updates = <String, Monster>{};
    if (updatedMonster != null) {
      updates[updatedMonster.id] = updatedMonster;
    }
    for (final extra in extraMonsterUpdates) {
      updates[extra.id] = extra;
    }
    if (updates.isNotEmpty) {
      monsters = [
        for (final m in monsters) updates[m.id] ?? m,
      ];
    }
    this.gameState = gameState;
  }

  @override
  Future<void> restartAdventure(GameState resetState) async {
    monsters = [
      for (final m in monsters) m.copyWith(currentHp: m.maxHp),
    ];
    gameState = resetState;
  }

  @override
  Future<void> updateTransaction(TransactionItem transaction) async {
    transactions = [
      for (final tx in transactions)
        if (tx.id == transaction.id) transaction else tx,
    ];
  }

  @override
  Future<void> deleteTransaction(String id) async {
    transactions = transactions.where((tx) => tx.id != id).toList();
  }

  @override
  Future<void> restoreTransaction(TransactionItem transaction) async {
    final exists = transactions.any((tx) => tx.id == transaction.id);
    if (!exists) {
      transactions = [transaction, ...transactions];
    }
  }

  @override
  Future<void> claimArticleAndUpdateBuff({
    required ClaimedArticle article,
    required GameState updatedState,
  }) async {
    if (!claimedArticles.any((a) => a.url == article.url)) {
      claimedArticles = [...claimedArticles, article];
    }
    gameState = updatedState;
  }

  @override
  Future<void> updateBudgets(List<Budget> updatedBudgets) async {
    budgets = List<Budget>.from(updatedBudgets);
  }

  @override
  Future<Map<String, dynamic>> exportSnapshot() async {
    return {
      'schema_version': 3,
      'exported_at': DateTime.now().toIso8601String(),
      'game_state': gameState.toJson(),
      'monsters': monsters.map((m) => m.toSyncJson()).toList(),
      'budgets': {
        for (final b in budgets) b.category.key: b.dailyLimit,
      },
      'wallets': wallets.map((w) => w.toSyncJson()).toList(),
      'transactions': transactions.map((t) => t.toDbMap()).toList(),
      'claimed_articles': claimedArticles.map((a) => a.toDbMap()).toList(),
    };
  }

  @override
  Future<void> importSnapshot(Map<String, dynamic> payload) async {
    final rawWallets = payload['wallets'] as List<dynamic>? ?? const [];
    final parsedWallets = <Wallet>[];
    for (final item in rawWallets) {
      if (item is Map<String, dynamic>) {
        parsedWallets.add(Wallet.fromMap(item));
      }
    }
    wallets = parsedWallets.isNotEmpty ? parsedWallets : [Wallet.defaultWallet()];
    final validWalletIds = {for (final w in wallets) w.id};
    final fallbackWalletId = wallets.first.id;

    final rawState = Map<String, dynamic>.from(
      payload['game_state'] as Map<String, dynamic>,
    );
    rawState['theme_mode'] = gameState.themeMode;
    gameState = GameState.fromMap(rawState);

    if (payload.containsKey('transactions')) {
      final rawTx = payload['transactions'] as List<dynamic>? ?? const [];
      transactions = [
        for (final row in rawTx)
          if (row is Map<String, dynamic>)
            TransactionItem.fromMap({
              ...row,
              'wallet_id': (() {
                final raw = (row['wallet_id'] as String?)?.trim();
                if (raw == null || raw.isEmpty || !validWalletIds.contains(raw)) {
                  return fallbackWalletId;
                }
                return raw;
              })(),
            }),
      ];
    }
  }

  @override
  Future<void> close() async {}
}

class FakeNotificationService implements NotificationService {
  bool enableResult = true;
  int enableCalls = 0;
  final List<bool> permissionRequests = [];
  int cancelCalls = 0;

  @override
  Future<void> init() async {}

  @override
  Future<bool> enableDailyReminder({bool requestPermission = true}) async {
    enableCalls += 1;
    permissionRequests.add(requestPermission);
    return enableResult;
  }

  @override
  Future<void> cancelDailyReminder() async {
    cancelCalls += 1;
  }
}

class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage([this.storedToken]);

  String? storedToken;

  @override
  Future<void> saveToken(String token) async {
    storedToken = token;
  }

  @override
  Future<String?> readToken() async => storedToken;

  @override
  Future<void> deleteToken() async {
    storedToken = null;
  }
}

class FakeAuthApiService implements AuthApiService {
  UserSession? sessionToReturn;
  ApiException? exceptionToThrow;

  @override
  Duration get timeout => const Duration(seconds: 5);

  @override
  Future<AuthResponse> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    final user = sessionToReturn ??
        UserSession(id: 1, displayName: displayName, email: email);
    return AuthResponse(token: 'fake-jwt-token', user: user);
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    final user = sessionToReturn ??
        UserSession(id: 1, displayName: 'Test User', email: email);
    return AuthResponse(token: 'fake-jwt-token', user: user);
  }

  @override
  Future<UserSession> me(String token) async {
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return sessionToReturn ??
        const UserSession(
          id: 1,
          displayName: 'Test User',
          email: 'test@finquest.app',
        );
  }

  @override
  Future<void> logout(String token) async {}
}

class FakeSyncApiService implements SyncApiService {
  @override
  Duration get timeout => const Duration(seconds: 5);

  Map<String, dynamic>? lastUploadedPayload;
  Map<String, dynamic>? payloadToRestore;

  @override
  Future<BackupResult> backup({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    lastUploadedPayload = payload;
    final txs = (payload['transactions'] as List?)?.length ?? 0;
    return BackupResult(
      message: 'Cadangan tersimpan.',
      transactionCount: txs,
      backedUpAt: DateTime.now(),
    );
  }

  @override
  Future<RestoreResult> restore({required String token}) async {
    return RestoreResult(
      payload: payloadToRestore ?? lastUploadedPayload ?? const {},
      backedUpAt: DateTime.now(),
    );
  }
}

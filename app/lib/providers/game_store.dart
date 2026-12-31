import 'dart:math';

import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../models/claimed_article.dart';
import '../models/equipment_item.dart';
import '../models/game_results.dart';
import '../models/game_state.dart';
import '../models/monster.dart';
import '../models/news_article.dart';
import '../models/transaction_item.dart';
import '../models/user_session.dart';
import '../models/wallet.dart';
import '../services/auth_api_service.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';
import '../services/sync_api_service.dart';
import '../services/token_storage.dart';
import '../utils/formatters.dart';
import 'game_rules.dart';

class GameStore extends ChangeNotifier {
  GameStore({
    required DatabaseHelper databaseHelper,
    required NotificationService notificationService,
    TokenStorage? tokenStorage,
    AuthApiService? authApiService,
    SyncApiService? syncApiService,
    Random? random,
  })  : _db = databaseHelper,
        _notifications = notificationService,
        _tokenStorage = tokenStorage ?? const TokenStorage(),
        _authApi = authApiService ?? AuthApiService(),
        _syncApi = syncApiService ?? SyncApiService(),
        _random = random ?? Random.secure();

  final DatabaseHelper _db;
  final NotificationService _notifications;
  final TokenStorage _tokenStorage;
  final AuthApiService _authApi;
  final SyncApiService _syncApi;
  final Random _random;

  bool _isLoading = true;
  String? _errorMessage;
  GameState _gameState = GameState.initial(todayKey());
  List<Monster> _monsters = const [];
  List<Budget> _budgets = const [];
  List<Wallet> _wallets = const [];
  Map<String, int> _walletBalances = const {};
  List<TransactionItem> _transactions = const [];
  List<ClaimedArticle> _claimedArticles = const [];
  Map<ExpenseCategory, int> _todaySpentByCategory = {
    for (final c in ExpenseCategory.values) c: 0,
  };
  int _totalSaving = 0;
  int _totalExpense = 0;
  UserSession? _session;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  GameState get gameState => _gameState;
  List<Monster> get monsters => _monsters;
  List<Budget> get budgets => _budgets;
  List<Wallet> get wallets => _wallets;
  Map<String, int> get walletBalances => _walletBalances;
  List<TransactionItem> get transactions => _transactions;

  Wallet get defaultWallet =>
      _wallets.isNotEmpty ? _wallets.first : Wallet.defaultWallet();

  Wallet walletById(String id) {
    for (final wallet in _wallets) {
      if (wallet.id == id) return wallet;
    }
    return defaultWallet;
  }

  int balanceForWallet(String id) => _walletBalances[id] ?? 0;

  int get totalMainBalance {
    var total = 0;
    for (final wallet in _wallets) {
      if (wallet.includeInTotal) {
        total += balanceForWallet(wallet.id);
      }
    }
    return total;
  }
  List<ClaimedArticle> get claimedArticles => _claimedArticles;
  Map<ExpenseCategory, int> get todaySpentByCategory => _todaySpentByCategory;
  int get totalSaving => _totalSaving;
  int get totalExpense => _totalExpense;
  UserSession? get session => _session;
  DateTime? get lastBackedUpAt => _session?.lastBackedUpAt;

  ThemeMode get themeMode => switch (_gameState.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Monster get activeMonster {
    for (final monster in _monsters) {
      if (monster.id == _gameState.currentMonsterId) {
        return monster;
      }
    }
    if (_monsters.isNotEmpty) return _monsters.first;
    return DatabaseHelper.defaultMonsters.first;
  }

  int get claimsTodayCount {
    final today = todayKey();
    return _claimedArticles.where((item) => item.claimedDate == today).length;
  }

  /// Local dates (`yyyy-MM-dd`) with at least one article claim.
  Set<String> get questClaimDates =>
      {for (final item in _claimedArticles) item.claimedDate};

  int get questStreakDays =>
      GameRules.questStreak(questClaimDates, todayKey());

  bool isArticleClaimed(String url) {
    return _claimedArticles.any((item) => item.url == url);
  }

  int budgetLimitFor(ExpenseCategory category) {
    for (final budget in _budgets) {
      if (budget.category == category) return budget.dailyLimit;
    }
    return category.defaultLimit;
  }

  int spentTodayFor(ExpenseCategory category) {
    return _todaySpentByCategory[category] ?? 0;
  }

  Future<void> init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _reloadAllFromDb();
      await checkDailyRollover();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memuat data lokal. Coba lagi.';
      notifyListeners();
      return;
    }

    // Force-stopping the app clears its alarms, so reschedule on every start.
    if (_gameState.reminderEnabled) await _syncReminderSchedule();

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) return;

    try {
      _session = await _authApi.me(token);
      notifyListeners();
    } on ApiException catch (err) {
      if (err.isUnauthorized) {
        await _tokenStorage.deleteToken();
        _session = null;
        notifyListeners();
      }
    }
  }

  Future<void> _reloadAllFromDb() async {
    final today = todayKey();
    _gameState = await _db.loadGameState();
    _monsters = List.unmodifiable(await _db.loadMonsters());
    _budgets = List.unmodifiable(await _db.loadBudgets());
    final loadedWallets = await _db.loadWallets();
    _wallets = List.unmodifiable(
      loadedWallets.isNotEmpty ? loadedWallets : [Wallet.defaultWallet()],
    );
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    _transactions = List.unmodifiable(await _db.loadRecentTransactions());
    _claimedArticles = List.unmodifiable(await _db.loadClaimedArticles());
    _todaySpentByCategory = Map.unmodifiable(
      await _db.loadTodaySpentByCategory(today),
    );
    final totals = await _db.loadTotals();
    _totalSaving = totals.totalSaving;
    _totalExpense = totals.totalExpense;
  }

  Future<void> checkDailyRollover() async {
    final today = todayKey();
    if (_gameState.lastRegenDate == today) return;

    final lastDate = DateTime.tryParse(_gameState.lastRegenDate);
    final todayDate = DateTime.tryParse(today);
    if (lastDate != null &&
        todayDate != null &&
        todayDate.isBefore(lastDate)) {
      return;
    }

    final regeneratedHp = GameRules.calculateDailyRegen(
      lastRegenDate: _gameState.lastRegenDate,
      todayDateKey: today,
      currentHp: _gameState.hp,
      maxHp: _gameState.maxHp,
    );

    final updatedState = _gameState.copyWith(
      hp: regeneratedHp,
      lastRegenDate: today,
    );

    await _db.saveGameState(updatedState);
    _gameState = updatedState;
    _todaySpentByCategory = Map.unmodifiable(
      await _db.loadTodaySpentByCategory(today),
    );
    notifyListeners();
  }

  Future<SavingResult> recordSaving({
    required int amount,
    required String description,
    String? walletId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Nominal harus lebih dari 0.',
      );
    }
    await checkDailyRollover();

    final cleanDesc = description.trim().isEmpty
        ? 'Tabungan'
        : description.trim();
    final resolvedWalletId = walletById(walletId ?? defaultWallet.id).id;
    final now = DateTime.now();
    final tx = TransactionItem(
      id: _generateUuidV4(),
      description: cleanDesc,
      amount: amount,
      type: TransactionType.saving,
      category: null,
      date: now,
      dateKey: dateKey(now),
      walletId: resolvedWalletId,
    );

    final isComplete = _gameState.isAdventureComplete;
    final damage = GameRules.calculateSavingDamage(
      amount: amount,
      attackBuff: _gameState.attackBuff,
      isAdventureComplete: isComplete,
      equipmentBonusAtk: _gameState.equipmentBonusAtk,
    );
    var goldEarned = GameRules.calculateSavingGold(amount);
    var expEarned = GameRules.calculateSavingExp(amount);
    final healAmount = GameRules.calculateSavingHeroHeal(amount);
    final nextHeroHp = min(_gameState.maxHp, _gameState.hp + healAmount);
    final hpRestored = nextHeroHp - _gameState.hp;

    Monster? updatedMonster;
    Monster? revivedNextMonster;
    var nextMonsterId = _gameState.currentMonsterId;
    var nextAdventureComplete = isComplete;
    String? defeatedMonsterName;

    if (!isComplete) {
      final current = activeMonster;
      final remainingHp = max(0, current.currentHp - damage);
      updatedMonster = current.copyWith(currentHp: remainingHp);

      if (remainingHp == 0) {
        defeatedMonsterName = current.name;
        goldEarned += GameRules.defeatGoldBonus;
        expEarned += GameRules.defeatExpBonus;

        final nextIndex =
            _monsters.indexWhere((m) => m.id == current.id) + 1;
        if (nextIndex < _monsters.length) {
          final candidate = _monsters[nextIndex];
          nextMonsterId = candidate.id;
          // Revive a previously defeated next monster when auto-advancing.
          if (candidate.currentHp <= 0) {
            revivedNextMonster = candidate.copyWith(currentHp: candidate.maxHp);
          }
        } else {
          nextAdventureComplete = true;
        }
      }
    }

    final nextExp = _gameState.exp + expEarned;
    final nextLevel = GameRules.levelFromExp(nextExp);
    final leveledUp = nextLevel > _gameState.level;

    final updatedState = _gameState.copyWith(
      gold: _gameState.gold + goldEarned,
      exp: nextExp,
      level: nextLevel,
      attackBuff: isComplete ? _gameState.attackBuff : 0,
      hp: nextHeroHp,
      currentMonsterId: nextMonsterId,
      isAdventureComplete: nextAdventureComplete,
    );

    await _db.commitTransactionMutation(
      gameState: updatedState,
      updatedMonster: updatedMonster,
      extraMonsterUpdates:
          revivedNextMonster != null ? [revivedNextMonster] : const [],
      transaction: tx,
    );

    _gameState = updatedState;
    final updatedById = <String, Monster>{};
    if (updatedMonster != null) {
      updatedById[updatedMonster.id] = updatedMonster;
    }
    if (revivedNextMonster != null) {
      updatedById[revivedNextMonster.id] = revivedNextMonster;
    }
    if (updatedById.isNotEmpty) {
      _monsters = List.unmodifiable([
        for (final m in _monsters) updatedById[m.id] ?? m,
      ]);
    }
    _transactions = List.unmodifiable([tx, ..._transactions].take(100));
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    _totalSaving += amount;
    notifyListeners();

    return SavingResult(
      damageDealt: damage,
      goldEarned: goldEarned,
      expEarned: expEarned,
      heroHpRestored: hpRestored,
      leveledUp: leveledUp,
      newLevel: nextLevel,
      defeatedMonsterName: defeatedMonsterName,
      adventureCompleted: nextAdventureComplete && !isComplete,
    );
  }

  Future<ExpenseResult> recordExpense({
    required int amount,
    required ExpenseCategory category,
    required String description,
    String? walletId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Nominal harus lebih dari 0.',
      );
    }
    await checkDailyRollover();

    final cleanDesc = description.trim().isEmpty
        ? category.label
        : description.trim();
    final resolvedWalletId = walletById(walletId ?? defaultWallet.id).id;
    final now = DateTime.now();
    final tx = TransactionItem(
      id: _generateUuidV4(),
      description: cleanDesc,
      amount: amount,
      type: TransactionType.expense,
      category: category,
      date: now,
      dateKey: dateKey(now),
      walletId: resolvedWalletId,
    );

    final limit = budgetLimitFor(category);
    final spentBefore = spentTodayFor(category);
    final overage = GameRules.newOverage(
      limit: limit,
      spentBefore: spentBefore,
      amount: amount,
    );
    final rawHpLost = GameRules.calculateOverageHpLost(overage);
    final hpLost = GameRules.calculateShieldedHpLost(
      rawHpLost: rawHpLost,
      shieldPercent: _gameState.shieldPercent,
    );
    final monsterHeal = GameRules.calculateMonsterHeal(
      overage: overage,
      isAdventureComplete: _gameState.isAdventureComplete,
    );

    final damageOutcome = hpLost > 0
        ? GameRules.applyHeroDamage(
            level: _gameState.level,
            exp: _gameState.exp,
            hp: _gameState.hp,
            maxHp: _gameState.maxHp,
            damage: hpLost,
          )
        : (
            level: _gameState.level,
            exp: _gameState.exp,
            hp: _gameState.hp,
            leveledDown: false,
          );

    Monster? updatedMonster;
    if (monsterHeal > 0 && !_gameState.isAdventureComplete) {
      final current = activeMonster;
      updatedMonster = current.copyWith(
        currentHp: min(current.maxHp, current.currentHp + monsterHeal),
      );
    }

    final updatedState = _gameState.copyWith(
      level: damageOutcome.level,
      exp: damageOutcome.exp,
      hp: damageOutcome.hp,
    );

    await _db.commitTransactionMutation(
      gameState: updatedState,
      updatedMonster: updatedMonster,
      transaction: tx,
    );

    _gameState = updatedState;
    if (updatedMonster != null) {
      _monsters = List.unmodifiable([
        for (final m in _monsters)
          if (m.id == updatedMonster.id) updatedMonster else m,
      ]);
    }
    _transactions = List.unmodifiable([tx, ..._transactions].take(100));
    _todaySpentByCategory = Map.unmodifiable({
      ..._todaySpentByCategory,
      category: spentBefore + amount,
    });
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    _totalExpense += amount;
    notifyListeners();

    return ExpenseResult(
      overageAmount: overage,
      hpLost: hpLost,
      monsterHealed: monsterHeal,
      leveledDown: damageOutcome.leveledDown,
      newLevel: damageOutcome.level,
    );
  }

  Future<void> restartAdventure() async {
    final firstId = _monsters.isNotEmpty ? _monsters.first.id : 'kopi';
    final resetState = _gameState.copyWith(
      currentMonsterId: firstId,
      isAdventureComplete: false,
    );

    await _db.restartAdventure(resetState);
    _gameState = resetState;
    _monsters = List.unmodifiable([
      for (final m in _monsters) m.copyWith(currentHp: m.maxHp),
    ]);
    notifyListeners();
  }

  Future<void> switchMonster(String monsterId) async {
    final index = _monsters.indexWhere((m) => m.id == monsterId);
    if (index == -1) return;
    final target = _monsters[index];
    if (target.currentHp <= 0) {
      await _db.resetMonsterHp(target.id, target.maxHp);
      _monsters = List.unmodifiable([
        for (final m in _monsters)
          if (m.id == target.id) m.copyWith(currentHp: m.maxHp) else m,
      ]);
    }
    final updated = _gameState.copyWith(
      currentMonsterId: monsterId,
      isAdventureComplete: false,
    );
    await _db.saveGameState(updated);
    _gameState = updated;
    notifyListeners();
  }

  Future<void> updateHeroName(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.length < 2 || trimmed.length > 20) return;
    final updated = _gameState.copyWith(heroName: trimmed);
    await _db.saveGameState(updated);
    _gameState = updated;
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionItem updated) async {
    await _db.updateTransaction(updated);
    await _reloadSummaryMetrics();
    notifyListeners();
  }

  Future<void> deleteTransaction(TransactionItem item) async {
    await _db.deleteTransaction(item.id);
    await _reloadSummaryMetrics();
    notifyListeners();
  }

  Future<void> restoreTransaction(TransactionItem item) async {
    await _db.restoreTransaction(item);
    await _reloadSummaryMetrics();
    notifyListeners();
  }

  Future<void> _reloadSummaryMetrics() async {
    _transactions = List.unmodifiable(await _db.loadRecentTransactions());
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    _todaySpentByCategory = Map.unmodifiable(
      await _db.loadTodaySpentByCategory(todayKey()),
    );
    final totals = await _db.loadTotals();
    _totalSaving = totals.totalSaving;
    _totalExpense = totals.totalExpense;
  }

  Future<Wallet> createWallet({
    required String name,
    required int initialBalance,
    required WalletIcon icon,
    required WalletColor color,
    required bool includeInTotal,
  }) async {
    if (_wallets.length >= Wallet.maxWallets) {
      throw StateError('Maksimal ${Wallet.maxWallets} dompet.');
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 30) {
      throw ArgumentError.value(name, 'name', 'Nama dompet 1-30 karakter.');
    }
    if (initialBalance < 0) {
      throw ArgumentError.value(
        initialBalance,
        'initialBalance',
        'Saldo awal tidak boleh negatif.',
      );
    }
    final nextSortOrder = _wallets.isEmpty
        ? 0
        : _wallets.map((w) => w.sortOrder).reduce(max) + 1;
    final wallet = Wallet(
      id: _generateUuidV4(),
      name: cleanName,
      initialBalance: initialBalance,
      icon: icon,
      color: color,
      includeInTotal: includeInTotal,
      sortOrder: nextSortOrder,
    );
    await _db.insertWallet(wallet);
    _wallets = List.unmodifiable(await _db.loadWallets());
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    notifyListeners();
    return wallet;
  }

  Future<void> updateWallet(Wallet wallet) async {
    await _db.updateWallet(wallet);
    _wallets = List.unmodifiable(await _db.loadWallets());
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    notifyListeners();
  }

  Future<void> deleteWallet(String walletId) async {
    if (_wallets.length <= 1) {
      throw StateError('Minimal harus ada 1 dompet.');
    }
    final fallback = _wallets.firstWhere(
      (w) => w.id != walletId,
      orElse: () => defaultWallet,
    );
    await _db.deleteWallet(walletId, fallbackWalletId: fallback.id);
    _wallets = List.unmodifiable(await _db.loadWallets());
    _transactions = List.unmodifiable(await _db.loadRecentTransactions());
    _walletBalances = Map.unmodifiable(await _db.loadWalletBalances());
    notifyListeners();
  }

  Future<ArticleClaimResult> claimArticle(NewsArticle article) async {
    if (isArticleClaimed(article.url)) {
      return const ArticleClaimResult(
        success: false,
        message: 'Artikel ini sudah pernah diklaim sebelumnya.',
      );
    }
    return _claimQuestStep(article.url);
  }

  /// Claim key of today's Tebas Godaan reward, stored like an article edition.
  String get _slashGameUrl =>
      'https://finquest.local/games/tebas-godaan?edition=${todayKey()}';

  bool get isSlashGameClaimedToday => isArticleClaimed(_slashGameUrl);

  /// Whether the next Tebas Godaan round can still pay a reward today.
  bool get canEarnSlashReward =>
      !isSlashGameClaimedToday &&
      claimsTodayCount < GameRules.maxQuestClaimsPerDay;

  /// Grants the first Tebas Godaan reward of the day as one quest step.
  Future<ArticleClaimResult> claimSlashGame(SlashRank rank) async {
    if (isSlashGameClaimedToday) {
      return const ArticleClaimResult(
        success: false,
        message: 'Hadiah game hari ini sudah diambil.',
      );
    }
    return _claimQuestStep(_slashGameUrl, bonusGold: rank.gold);
  }

  /// Commits one daily quest step with its buff, EXP, streak, and chest.
  Future<ArticleClaimResult> _claimQuestStep(
    String url, {
    int bonusGold = 0,
  }) async {
    if (claimsTodayCount >= GameRules.maxQuestClaimsPerDay) {
      return const ArticleClaimResult(
        success: false,
        message: 'Batas 3 misi harian sudah tercapai.',
      );
    }

    final today = todayKey();
    final claimsBefore = claimsTodayCount;
    final buffAdded = GameRules.questBuffGain(_gameState.attackBuff);
    final streakDays =
        GameRules.questStreak({...questClaimDates, today}, today);
    final streakBonus =
        claimsBefore == 0 ? GameRules.streakBonusGold(streakDays) : 0;
    // The last daily claim happens once per day, so it opens the chest.
    final chest = claimsBefore + 1 == GameRules.maxQuestClaimsPerDay
        ? GameRules.chestTierForRoll(_random.nextInt(100))
        : null;
    final goldEarned = bonusGold +
        (buffAdded == 0 ? GameRules.questFullBuffGold : 0) +
        streakBonus +
        (chest?.gold ?? 0);
    final expEarned = GameRules.questExpPerArticle + (chest?.exp ?? 0);
    final nextExp = _gameState.exp + expEarned;
    final nextLevel = GameRules.levelFromExp(nextExp);
    final leveledUp = nextLevel > _gameState.level;

    final claimed = ClaimedArticle(
      url: url,
      claimedDate: today,
    );
    final updatedState = _gameState.copyWith(
      attackBuff: _gameState.attackBuff + buffAdded,
      gold: _gameState.gold + goldEarned,
      exp: nextExp,
      level: nextLevel,
    );

    await _db.claimArticleAndUpdateBuff(
      article: claimed,
      updatedState: updatedState,
    );

    _gameState = updatedState;
    _claimedArticles = List.unmodifiable([..._claimedArticles, claimed]);
    notifyListeners();

    return ArticleClaimResult(
      success: true,
      message: buffAdded > 0
          ? 'Berhasil klaim +$buffAdded Attack Buff!'
          : 'Buff ATK penuh, diganti +${GameRules.questFullBuffGold} Gold!',
      buffAdded: buffAdded,
      goldEarned: goldEarned,
      expEarned: expEarned,
      chestTier: chest,
      streakDays: streakDays,
      streakBonusGold: streakBonus,
      leveledUp: leveledUp,
      newLevel: nextLevel,
    );
  }

  Future<PurchaseResult> purchaseEquipment(EquipmentItem item) async {
    if (_gameState.ownedItems.contains(item.id)) {
      return const PurchaseResult(
        success: false,
        message: 'Item ini sudah kamu miliki.',
      );
    }
    if (_gameState.gold < item.price) {
      return const PurchaseResult(
        success: false,
        message: 'Gold belum cukup untuk membeli item ini.',
      );
    }

    final nextOwned = List<String>.unmodifiable([..._gameState.ownedItems, item.id]);
    var nextState = _gameState.copyWith(
      gold: _gameState.gold - item.price,
      ownedItems: nextOwned,
    );
    nextState = _applyEquipSlot(nextState, item.slot, item.id);

    await _db.saveGameState(nextState);
    _gameState = nextState;
    notifyListeners();

    return PurchaseResult(
      success: true,
      message: '${item.name} berhasil dibeli dan dipasang!',
    );
  }

  Future<void> equipItem(EquipmentSlot slot, String? itemId) async {
    if (itemId != null && !_gameState.ownedItems.contains(itemId)) {
      return;
    }
    final nextState = _applyEquipSlot(_gameState, slot, itemId);
    await _db.saveGameState(nextState);
    _gameState = nextState;
    notifyListeners();
  }

  GameState _applyEquipSlot(
    GameState state,
    EquipmentSlot slot,
    String? itemId,
  ) {
    return switch (slot) {
      EquipmentSlot.armor => state.copyWith(equippedArmor: itemId),
      EquipmentSlot.headgear => state.copyWith(equippedHeadgear: itemId),
      EquipmentSlot.weapon => state.copyWith(equippedWeapon: itemId),
    };
  }

  Future<void> updateBudgets(List<Budget> updatedBudgets) async {
    await _db.updateBudgets(updatedBudgets);
    _budgets = List.unmodifiable(updatedBudgets);
    notifyListeners();
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    final encoded = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    if (_gameState.themeMode == encoded) return;
    final updated = _gameState.copyWith(themeMode: encoded);
    await _db.saveGameState(updated);
    _gameState = updated;
    notifyListeners();
  }

  Future<bool> toggleReminder(bool enabled) async {
    if (enabled) {
      final granted = await _notifications.enableDailyReminder();
      if (!granted) {
        final reverted = _gameState.copyWith(reminderEnabled: false);
        await _db.saveGameState(reverted);
        _gameState = reverted;
        notifyListeners();
        return false;
      }
      final updated = _gameState.copyWith(reminderEnabled: true);
      await _db.saveGameState(updated);
      _gameState = updated;
      notifyListeners();
      return true;
    }

    await _notifications.cancelDailyReminder();
    final updated = _gameState.copyWith(reminderEnabled: false);
    await _db.saveGameState(updated);
    _gameState = updated;
    notifyListeners();
    return true;
  }

  /// Makes the device schedule match the saved setting without prompting.
  ///
  /// Turns the setting off when notifications are not permitted, so the switch
  /// never claims a reminder that cannot appear.
  Future<void> _syncReminderSchedule() async {
    if (!_gameState.reminderEnabled) {
      await _notifications.cancelDailyReminder();
      return;
    }
    final scheduled =
        await _notifications.enableDailyReminder(requestPermission: false);
    if (scheduled) return;
    final reverted = _gameState.copyWith(reminderEnabled: false);
    await _db.saveGameState(reverted);
    _gameState = reverted;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final auth = await _authApi.login(email: email, password: password);
    await _tokenStorage.saveToken(auth.token);
    var nextSession = auth.user;
    try {
      nextSession = await _authApi.me(auth.token);
    } on ApiException {
      // Fall back to login response user if /me fails transiently.
    }
    _session = nextSession;
    notifyListeners();
  }

  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    final trimmedName = displayName.trim();
    final auth = await _authApi.register(
      displayName: trimmedName,
      email: email,
      password: password,
    );
    await _tokenStorage.saveToken(auth.token);
    if (trimmedName.isNotEmpty) {
      final updated = _gameState.copyWith(heroName: trimmedName);
      await _db.saveGameState(updated);
      _gameState = updated;
    }
    _session = auth.user;
    notifyListeners();
  }

  Future<void> logout() async {
    final token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      try {
        await _authApi.logout(token);
      } on ApiException {
        // Always clear local session token even when server is unreachable.
      }
    }
    await _tokenStorage.deleteToken();
    _session = null;
    notifyListeners();
  }

  Future<void> backupToCloud() async {
    final token = await _requireToken();
    final payload = await _db.exportSnapshot();
    final result = await _syncApi.backup(token: token, payload: payload);
    _session = _session?.copyWith(
      lastBackedUpAt: result.backedUpAt ?? DateTime.now(),
    );
    notifyListeners();
  }

  Future<void> restoreFromCloud() async {
    final token = await _requireToken();
    final result = await _syncApi.restore(token: token);
    await _db.importSnapshot(result.payload);
    await _reloadAllFromDb();
    await _syncReminderSchedule();
    if (result.backedUpAt != null) {
      _session = _session?.copyWith(lastBackedUpAt: result.backedUpAt);
    }
    notifyListeners();
  }

  Future<String> _requireToken() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi tidak ditemukan. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    return token;
  }

  String _generateUuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}-'
        '${hex(bytes[4])}${hex(bytes[5])}-'
        '${hex(bytes[6])}${hex(bytes[7])}-'
        '${hex(bytes[8])}${hex(bytes[9])}-'
        '${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
  }
}

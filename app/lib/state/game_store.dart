import 'package:flutter/foundation.dart';

import '../models/user_session.dart';
import '../services/auth_api_service.dart';
import '../services/database_helper.dart';
import '../services/sync_api_service.dart';
import '../services/token_storage.dart';

class GameStore extends ChangeNotifier {
  GameStore({
    DatabaseHelper? databaseHelper,
    TokenStorage? tokenStorage,
    AuthApiService? authApiService,
    SyncApiService? syncApiService,
  }) : _db = databaseHelper ?? DatabaseHelper.instance,
       _tokenStorage = tokenStorage ?? const TokenStorage(),
       _authApi = authApiService ?? AuthApiService(),
       _syncApi = syncApiService ?? SyncApiService();

  factory GameStore.preview({
    String heroName = 'Pahlawan Hemat',
    int level = 1,
    int hp = 100,
    int maxHp = 100,
    int gold = 0,
    int transactionCount = 0,
    UserSession? session,
  }) {
    return GameStore._preview(
      heroName,
      level,
      hp,
      maxHp,
      gold,
      transactionCount,
      session,
    );
  }

  GameStore._preview(
    this._heroName,
    this._level,
    this._hp,
    this._maxHp,
    this._gold,
    this._transactionCount,
    this._session,
  ) : _db = DatabaseHelper.instance,
      _tokenStorage = const TokenStorage(),
      _authApi = AuthApiService(),
      _syncApi = SyncApiService(),
      _isInitialized = true;

  final DatabaseHelper _db;
  final TokenStorage _tokenStorage;
  final AuthApiService _authApi;
  final SyncApiService _syncApi;

  bool _isInitialized = false;
  String _heroName = 'Pahlawan Hemat';
  int _level = 1;
  int _hp = 100;
  int _maxHp = 100;
  int _gold = 0;
  int _transactionCount = 0;
  UserSession? _session;

  bool get isInitialized => _isInitialized;
  String get heroName => _heroName;
  int get level => _level;
  int get hp => _hp;
  int get maxHp => _maxHp;
  int get gold => _gold;
  int get transactionCount => _transactionCount;
  UserSession? get session => _session;

  Future<void> init() async {
    await _loadLocalSummary();
    _isInitialized = true;
    notifyListeners();

    final String? token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return;
    }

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

  Future<void> _loadLocalSummary() async {
    final Map<String, Object?>? state = await _db.getGameState();
    final List<Map<String, Object?>> transactions =
        await _db.getRecentTransactions(limit: 100);
    if (state != null) {
      _heroName = state['hero_name'] as String;
      _level = (state['level']! as num).toInt();
      _hp = (state['hp']! as num).toInt();
      _maxHp = (state['max_hp']! as num).toInt();
      _gold = (state['gold']! as num).toInt();
    }
    _transactionCount = transactions.length;
  }

  Future<void> login(String email, String password) async {
    final AuthResponse auth = await _authApi.login(
      email: email,
      password: password,
    );
    await _tokenStorage.saveToken(auth.token);
    UserSession nextSession = auth.user;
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
    final AuthResponse auth = await _authApi.register(
      displayName: displayName,
      email: email,
      password: password,
    );
    await _tokenStorage.saveToken(auth.token);
    _session = auth.user;
    notifyListeners();
  }

  Future<void> logout() async {
    final String? token = await _tokenStorage.readToken();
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
    final String token = await _requireToken();
    final Map<String, dynamic> payload = await _db.exportBackup();
    final BackupResult result = await _syncApi.backup(
      token: token,
      payload: payload,
    );
    _session = _session?.copyWith(
      lastBackedUpAt: result.backedUpAt ?? DateTime.now(),
    );
    notifyListeners();
  }

  Future<void> restoreFromCloud() async {
    final String token = await _requireToken();
    final RestoreResult result = await _syncApi.restore(token: token);
    await _db.importBackup(result.payload);
    await _loadLocalSummary();
    if (result.backedUpAt != null) {
      _session = _session?.copyWith(lastBackedUpAt: result.backedUpAt);
    }
    notifyListeners();
  }

  Future<String> _requireToken() async {
    final String? token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sesi tidak ditemukan. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    return token;
  }
}

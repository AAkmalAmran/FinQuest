import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/game_results.dart';

abstract class SyncService {
  Future<MockUserSession?> getCurrentSession();
  Future<MockUserSession> login({
    required String email,
    required String password,
  });
  Future<MockUserSession> register({
    required String displayName,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<DateTime> backup(Map<String, dynamic> snapshot);
  Future<Map<String, dynamic>> restore();
  Future<DateTime?> getLastBackupTime();
}

class MockSyncService implements SyncService {
  MockUserSession? _session;
  DateTime? _lastBackedUpAt;

  Future<File> _backupFile() async {
    final dir = await getDatabasesPath();
    return File(p.join(dir, 'finquest_mock_cloud_backup.json'));
  }

  @override
  Future<MockUserSession?> getCurrentSession() async => _session;

  @override
  Future<MockUserSession> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final cleanEmail = email.trim();
    final namePart = cleanEmail.split('@').first;
    final displayName = namePart.isEmpty
        ? 'Pahlawan Hemat'
        : namePart[0].toUpperCase() + namePart.substring(1);
    _session = MockUserSession(
      id: 1,
      displayName: displayName,
      email: cleanEmail,
    );
    return _session!;
  }

  @override
  Future<MockUserSession> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _session = MockUserSession(
      id: 1,
      displayName: displayName.trim(),
      email: email.trim(),
    );
    return _session!;
  }

  @override
  Future<void> logout() async {
    _session = null;
  }

  @override
  Future<DateTime> backup(Map<String, dynamic> snapshot) async {
    if (_session == null) {
      throw StateError('Silakan masuk terlebih dahulu.');
    }
    final file = await _backupFile();
    final now = DateTime.now();
    final envelope = {
      'backed_up_at': now.toIso8601String(),
      'user_email': _session!.email,
      'payload': snapshot,
    };
    await file.writeAsString(jsonEncode(envelope));
    _lastBackedUpAt = now;
    return now;
  }

  @override
  Future<Map<String, dynamic>> restore() async {
    if (_session == null) {
      throw StateError('Silakan masuk terlebih dahulu.');
    }
    final file = await _backupFile();
    if (!await file.exists()) {
      throw const FormatException('Belum ada cadangan tersimpan.');
    }
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final backedUpStr = decoded['backed_up_at'] as String?;
    if (backedUpStr != null) {
      _lastBackedUpAt = DateTime.tryParse(backedUpStr);
    }
    final payload = decoded['payload'] as Map<String, dynamic>?;
    if (payload == null) {
      throw const FormatException('Format cadangan tidak valid.');
    }
    return payload;
  }

  @override
  Future<DateTime?> getLastBackupTime() async {
    if (_lastBackedUpAt != null) return _lastBackedUpAt;
    final file = await _backupFile();
    if (!await file.exists()) return null;
    try {
      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final str = decoded['backed_up_at'] as String?;
      _lastBackedUpAt = str != null ? DateTime.tryParse(str) : null;
      return _lastBackedUpAt;
    } catch (_) {
      return null;
    }
  }
}

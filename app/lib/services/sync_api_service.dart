import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_api_service.dart';

class BackupResult {
  const BackupResult({
    required this.message,
    required this.transactionCount,
    this.backedUpAt,
  });

  final String message;
  final int transactionCount;
  final DateTime? backedUpAt;
}

class RestoreResult {
  const RestoreResult({
    required this.payload,
    this.backedUpAt,
  });

  final DateTime? backedUpAt;
  final Map<String, dynamic> payload;
}

class SyncApiService {
  SyncApiService({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _baseUrl = _normalizeBaseUrl(baseUrl ?? AuthApiService.defaultBaseUrl);

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  static String _normalizeBaseUrl(String raw) {
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl/api/v1$path');

  Map<String, String> _headers(String token) {
    return <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<BackupResult> backup({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    final http.Response response = await AuthApiService.executeRequest(
      () => _client.post(
        _uri('/sync/backup'),
        headers: _headers(token),
        body: jsonEncode(payload),
      ),
      timeout,
    );

    final Map<String, dynamic> data =
        AuthApiService.decodeJsonMapOrThrow(response);
    final Object? rawMessage = data['message'];
    final Object? rawCount = data['transaction_count'];
    if (rawMessage is! String || rawCount is! num) {
      throw const ApiException('Respons server tidak valid.');
    }

    final Object? rawTimestamp = data['backed_up_at'];
    final DateTime? backedUpAt = rawTimestamp is String
        ? DateTime.tryParse(rawTimestamp)
        : null;

    return BackupResult(
      message: rawMessage,
      transactionCount: rawCount.toInt(),
      backedUpAt: backedUpAt,
    );
  }

  Future<RestoreResult> restore({required String token}) async {
    final http.Response response = await AuthApiService.executeRequest(
      () => _client.get(
        _uri('/sync/restore'),
        headers: _headers(token),
      ),
      timeout,
    );

    if (response.statusCode == 404) {
      final ApiException parsed = AuthApiService.exceptionFromResponse(
        response,
      );
      throw ApiException(
        parsed.message == 'Data tidak ditemukan di server.'
            ? 'Belum ada cadangan di server.'
            : parsed.message,
        statusCode: 404,
      );
    }

    final Map<String, dynamic> data =
        AuthApiService.decodeJsonMapOrThrow(response);
    final Object? rawPayload = data['payload'];
    if (rawPayload is! Map<String, dynamic>) {
      throw const ApiException('Respons server tidak valid.');
    }

    final Object? rawTimestamp = data['backed_up_at'];
    final DateTime? backedUpAt = rawTimestamp is String
        ? DateTime.tryParse(rawTimestamp)
        : null;

    return RestoreResult(
      backedUpAt: backedUpAt,
      payload: rawPayload,
    );
  }
}

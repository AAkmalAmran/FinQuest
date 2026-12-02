import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/user_session.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const <String, List<String>>{},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isValidationError => statusCode == 422;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
  });

  final String token;
  final UserSession user;
}

class AuthApiService {
  AuthApiService({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl);

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  static String _normalizeBaseUrl(String raw) {
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl/api/v1$path');

  Map<String, String> _headers({String? token}) {
    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<AuthResponse> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final http.Response response = await _send(
      () => _client.post(
        _uri('/auth/register'),
        headers: _headers(),
        body: jsonEncode(<String, dynamic>{
          'display_name': displayName,
          'email': email,
          'password': password,
        }),
      ),
    );

    final Map<String, dynamic> data = decodeJsonMapOrThrow(response);
    final Object? rawUser = data['user'];
    final Object? rawToken = data['token'];
    if (rawUser is! Map<String, dynamic> || rawToken is! String) {
      throw const ApiException('Respons server tidak valid.');
    }

    return AuthResponse(
      token: rawToken,
      user: UserSession.fromMap(rawUser),
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final http.Response response = await _send(
      () => _client.post(
        _uri('/auth/login'),
        headers: _headers(),
        body: jsonEncode(<String, dynamic>{
          'email': email,
          'password': password,
        }),
      ),
    );

    final Map<String, dynamic> data = decodeJsonMapOrThrow(response);
    final Object? rawUser = data['user'];
    final Object? rawToken = data['token'];
    if (rawUser is! Map<String, dynamic> || rawToken is! String) {
      throw const ApiException('Respons server tidak valid.');
    }

    return AuthResponse(
      token: rawToken,
      user: UserSession.fromMap(rawUser),
    );
  }

  Future<UserSession> me(String token) async {
    final http.Response response = await _send(
      () => _client.get(
        _uri('/auth/me'),
        headers: _headers(token: token),
      ),
    );

    final Map<String, dynamic> data = decodeJsonMapOrThrow(response);
    final Object? rawUser = data['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw const ApiException('Respons server tidak valid.');
    }

    final Object? rawTimestamp = data['last_backed_up_at'];
    final DateTime? lastBackedUpAt = rawTimestamp is String
        ? DateTime.tryParse(rawTimestamp)
        : null;

    return UserSession.fromMap(rawUser, lastBackedUpAt: lastBackedUpAt);
  }

  Future<void> logout(String token) async {
    final http.Response response = await _send(
      () => _client.post(
        _uri('/auth/logout'),
        headers: _headers(token: token),
      ),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw exceptionFromResponse(response);
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() request) {
    return executeRequest(request, timeout);
  }

  static Future<http.Response> executeRequest(
    Future<http.Response> Function() request,
    Duration timeout,
  ) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Koneksi ke server terlalu lama. Coba lagi.');
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi jaringan kamu.',
      );
    } on http.ClientException {
      throw const ApiException('Gagal menghubungi server. Coba lagi.');
    }
  }

  static Map<String, dynamic> decodeJsonMapOrThrow(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw exceptionFromResponse(response);
    }

    try {
      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Respons server tidak valid.');
      }
      return decoded;
    } on FormatException {
      throw const ApiException('Respons server tidak valid.');
    }
  }

  static ApiException exceptionFromResponse(http.Response response) {
    String? serverMessage;
    final Map<String, List<String>> fieldErrors = <String, List<String>>{};

    if (response.body.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final Object? msg = decoded['message'];
          if (msg is String && msg.trim().isNotEmpty) {
            serverMessage = msg.trim();
          }

          final Object? rawErrors = decoded['errors'];
          if (rawErrors is Map<String, dynamic>) {
            for (final MapEntry<String, dynamic> entry in rawErrors.entries) {
              if (entry.value is List) {
                final List<String> messages = (entry.value as List<dynamic>)
                    .whereType<String>()
                    .toList();
                if (messages.isNotEmpty) {
                  fieldErrors[entry.key] = messages;
                }
              }
            }
          }
        }
      } on FormatException {
        // Ignore non-JSON error bodies and use safe fallback below.
      }
    }

    final String fallbackMessage = switch (response.statusCode) {
      401 => 'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.',
      404 => 'Data tidak ditemukan di server.',
      422 => 'Data yang dikirim tidak valid.',
      _ => 'Terjadi kesalahan pada server. Coba lagi nanti.',
    };

    return ApiException(
      serverMessage ?? fallbackMessage,
      statusCode: response.statusCode,
      fieldErrors: fieldErrors,
    );
  }
}

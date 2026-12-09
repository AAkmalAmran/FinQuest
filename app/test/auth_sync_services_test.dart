import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:finquest/models/user_session.dart';
import 'package:finquest/services/auth_api_service.dart';
import 'package:finquest/services/sync_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('UserSession', () {
    test('fromMap, toMap, copyWith, and equality work correctly', () {
      final DateTime backupTime = DateTime.parse('2026-11-25T13:00:00.000Z');
      final UserSession session = UserSession.fromMap(
        <String, dynamic>{
          'id': 7,
          'display_name': 'Pahlawan Hemat',
          'email': 'budi@finquest.test',
        },
        lastBackedUpAt: backupTime,
      );

      expect(session.id, 7);
      expect(session.displayName, 'Pahlawan Hemat');
      expect(session.email, 'budi@finquest.test');
      expect(session.lastBackedUpAt, backupTime);

      final Map<String, dynamic> serialized = session.toMap();
      expect(serialized['id'], 7);
      expect(serialized['display_name'], 'Pahlawan Hemat');
      expect(serialized['email'], 'budi@finquest.test');
      expect(serialized['last_backed_up_at'], backupTime.toIso8601String());

      final UserSession roundTrip = UserSession.fromMap(serialized);
      expect(roundTrip, session);

      final UserSession cleared = session.copyWith(clearLastBackedUpAt: true);
      expect(cleared.lastBackedUpAt, isNull);
    });
  });

  group('AuthApiService', () {
    test('register parses 201 token and UserSession', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://10.0.2.2:8000/api/v1/auth/register');
        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['display_name'], 'Budi');
        expect(body['email'], 'budi@finquest.test');
        expect(body['password'], 'password123');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'token': 'jwt-token-123',
            'user': <String, dynamic>{
              'id': 1,
              'display_name': 'Budi',
              'email': 'budi@finquest.test',
            },
          }),
          201,
        );
      });

      final AuthApiService service = AuthApiService(client: mockClient);
      final AuthResponse result = await service.register(
        displayName: 'Budi',
        email: 'budi@finquest.test',
        password: 'password123',
      );

      expect(result.token, 'jwt-token-123');
      expect(result.user.id, 1);
      expect(result.user.displayName, 'Budi');
    });

    test('login maps 401 and 422 field errors cleanly', () async {
      final MockClient client401 = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'message': 'Email atau kata sandi salah.',
          }),
          401,
        );
      });
      final AuthApiService auth401 = AuthApiService(client: client401);
      await expectLater(
        () => auth401.login(email: 'a@b.com', password: 'wrong'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.isUnauthorized, 'isUnauthorized', true)
              .having(
                (ApiException e) => e.message,
                'message',
                'Email atau kata sandi salah.',
              ),
        ),
      );

      final MockClient client422 = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'message': 'Data pendaftaran tidak valid.',
            'errors': <String, dynamic>{
              'email': <String>['Email sudah terdaftar.'],
            },
          }),
          422,
        );
      });
      final AuthApiService auth422 = AuthApiService(client: client422);
      await expectLater(
        () => auth422.register(
          displayName: 'Budi',
          email: 'budi@finquest.test',
          password: 'password123',
        ),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException e) => e.isValidationError,
                'isValidationError',
                true,
              )
              .having(
                (ApiException e) => e.fieldErrors['email'],
                'email errors',
                <String>['Email sudah terdaftar.'],
              ),
        ),
      );
    });

    test('me parses last_backed_up_at and logout succeeds on 204', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.headers['Authorization'], 'Bearer token-abc');
        if (request.url.path.endsWith('/me')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'user': <String, dynamic>{
                'id': 3,
                'display_name': 'Siti',
                'email': 'siti@finquest.test',
              },
              'last_backed_up_at': '2026-11-25T13:00:00.000Z',
            }),
            200,
          );
        }
        expect(request.url.path.endsWith('/logout'), true);
        return http.Response('', 204);
      });

      final AuthApiService service = AuthApiService(client: mockClient);
      final UserSession user = await service.me('token-abc');
      expect(user.id, 3);
      expect(user.lastBackedUpAt, DateTime.parse('2026-11-25T13:00:00.000Z'));

      await service.logout('token-abc');
    });

    test('maps SocketException and TimeoutException to Indonesian messages', () async {
      final AuthApiService socketService = AuthApiService(
        client: MockClient((http.Request _) async {
          throw const SocketException('No route to host');
        }),
      );
      await expectLater(
        () => socketService.login(email: 'a@b.com', password: 'password123'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.message,
            'message',
            'Tidak dapat terhubung ke server. Periksa koneksi jaringan kamu.',
          ),
        ),
      );

      final AuthApiService timeoutService = AuthApiService(
        client: MockClient((http.Request _) async {
          throw TimeoutException('Timed out');
        }),
      );
      await expectLater(
        () => timeoutService.login(email: 'a@b.com', password: 'password123'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.message,
            'message',
            'Koneksi ke server terlalu lama. Coba lagi.',
          ),
        ),
      );
    });
  });

  group('SyncApiService', () {
    test('backup parses 200 response and restore parses 200 payload', () async {
      final Map<String, dynamic> samplePayload = <String, dynamic>{
        'schema_version': 2,
        'game_state': <String, dynamic>{'hero_name': 'Pahlawan Hemat'},
        'monsters': <Map<String, dynamic>>[],
        'budgets': <String, dynamic>{'food': 50000},
        'transactions': <Map<String, dynamic>>[],
        'claimed_articles': <Map<String, dynamic>>[],
      };

      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.headers['Authorization'], 'Bearer sync-jwt');
        if (request.url.path.endsWith('/sync/backup')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Data berhasil dicadangkan ke server.',
              'transaction_count': 4,
              'backed_up_at': '2026-11-25T13:00:00.000Z',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode(<String, dynamic>{
            'backed_up_at': '2026-11-25T13:00:00.000Z',
            'payload': samplePayload,
          }),
          200,
        );
      });

      final SyncApiService service = SyncApiService(client: mockClient);
      final BackupResult backupRes = await service.backup(
        token: 'sync-jwt',
        payload: samplePayload,
      );
      expect(backupRes.message, 'Data berhasil dicadangkan ke server.');
      expect(backupRes.transactionCount, 4);
      expect(
        backupRes.backedUpAt,
        DateTime.parse('2026-11-25T13:00:00.000Z'),
      );

      final RestoreResult restoreRes = await service.restore(token: 'sync-jwt');
      expect(restoreRes.payload, samplePayload);
    });

    test('restore maps 404 to Indonesian empty backup message', () async {
      final SyncApiService service = SyncApiService(
        client: MockClient((http.Request _) async {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'message': 'Belum ada cadangan di server.',
            }),
            404,
          );
        }),
      );

      await expectLater(
        () => service.restore(token: 'sync-jwt'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.isNotFound, 'isNotFound', true)
              .having(
                (ApiException e) => e.message,
                'message',
                'Belum ada cadangan di server.',
              ),
        ),
      );
    });
  });
}

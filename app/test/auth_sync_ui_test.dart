import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/user_session.dart';
import 'package:finquest/screens/auth/login_screen.dart';
import 'package:finquest/screens/auth/register_screen.dart';
import 'package:finquest/screens/profile/widgets/cloud_sync_card.dart';
import 'package:finquest/services/auth_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrapScreen(Widget child, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      home: child,
    );
  }

  group('LoginScreen', () {
    testWidgets('validates empty/invalid input and toggles password visibility', (
      WidgetTester tester,
    ) async {
      bool called = false;
      await tester.pumpWidget(
        wrapScreen(
          LoginScreen(
            onLogin: (_, _) async {
              called = true;
            },
          ),
        ),
      );

      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
      expect(called, isFalse);

      await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Format email tidak valid.'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('shows cleaned error banner on failure and pops on success', (
      WidgetTester tester,
    ) async {
      bool shouldFail = true;
      String? capturedEmail;
      String? capturedPassword;

      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => LoginScreen(
                        onLogin: (String email, String password) async {
                          capturedEmail = email;
                          capturedPassword = password;
                          if (shouldFail) {
                            throw const ApiException(
                              'Email atau kata sandi salah.',
                              statusCode: 401,
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Buka Login'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Login'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        '  Budi@FinQuest.Test ',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(capturedEmail, 'budi@finquest.test');
      expect(capturedPassword, 'password123');
      expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
      expect(find.textContaining('ApiException'), findsNothing);

      shouldFail = false;
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Buka Login'), findsOneWidget);
    });

    testWidgets('renders without overflow on 360x640 Light and Dark themes', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapScreen(
          LoginScreen(
            onLogin: (_, _) async {},
            onRegister: (_, _, _) async {},
          ),
          theme: AppTheme.light,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Masuk Akun'), findsOneWidget);

      await tester.pumpWidget(
        wrapScreen(
          LoginScreen(
            onLogin: (_, _) async {},
            onRegister: (_, _, _) async {},
          ),
          theme: AppTheme.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Masuk Akun'), findsOneWidget);
    });
  });

  group('RegisterScreen', () {
    testWidgets('validates 4 fields and pops after successful registration', (
      WidgetTester tester,
    ) async {
      String? capturedName;
      String? capturedEmail;
      String? capturedPassword;

      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => RegisterScreen(
                        onRegister: (
                          String name,
                          String email,
                          String password,
                        ) async {
                          capturedName = name;
                          capturedEmail = email;
                          capturedPassword = password;
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Buka Daftar'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Daftar'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'A');
      await tester.enterText(find.byType(TextFormField).at(1), 'salah');
      await tester.enterText(find.byType(TextFormField).at(2), '123');
      await tester.enterText(find.byType(TextFormField).at(3), '456');
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Nama pahlawan harus 2 hingga 20 karakter.'),
        findsOneWidget,
      );
      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
      expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        '  Pahlawan Hemat ',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Budi@FinQuest.Test',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password123');
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(capturedName, 'Pahlawan Hemat');
      expect(capturedEmail, 'budi@finquest.test');
      expect(capturedPassword, 'password123');
      expect(find.text('Buka Daftar'), findsOneWidget);
    });

    testWidgets('LoginScreen -> RegisterScreen flow pops back on registration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => LoginScreen(
                        onLogin: (_, _) async {},
                        onRegister: (_, _, _) async {},
                      ),
                    ),
                  );
                },
                child: const Text('Root Profil'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Root Profil'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Belum punya akun? Daftar sekarang'));
      await tester.tap(find.text('Belum punya akun? Daftar sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Siti Hemat');
      await tester.enterText(find.byType(TextFormField).at(1), 'siti@test.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password123');
      await tester.ensureVisible(find.text('Daftar'));
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();

      expect(find.text('Root Profil'), findsOneWidget);
    });

    testWidgets('RegisterScreen -> LoginScreen flow pops back on login', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => RegisterScreen(
                        onRegister: (_, _, _) async {},
                        onLogin: (_, _) async {},
                      ),
                    ),
                  );
                },
                child: const Text('Root Profil'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Root Profil'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sudah punya akun? Masuk'));
      await tester.tap(find.text('Sudah punya akun? Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk Akun'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'siti@test.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.ensureVisible(find.text('Masuk'));
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Root Profil'), findsOneWidget);
    });

    testWidgets('renders without overflow on 360x640 Light and Dark themes', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapScreen(
          RegisterScreen(
            onRegister: (_, _, _) async {},
            onLogin: (_, _) async {},
          ),
          theme: AppTheme.light,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Daftar Akun'), findsOneWidget);

      await tester.pumpWidget(
        wrapScreen(
          RegisterScreen(
            onRegister: (_, _, _) async {},
            onLogin: (_, _) async {},
          ),
          theme: AppTheme.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Daftar Akun'), findsOneWidget);
    });
  });

  group('CloudSyncCard', () {
    testWidgets('shows Guest CTAs and navigates to LoginScreen and RegisterScreen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapScreen(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: CloudSyncCard(
                session: null,
                onLogin: (_, _) async {},
                onRegister: (_, _, _) async {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Akun & Cadangan Cloud'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Daftar Akun'), findsOneWidget);

      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk Akun'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Daftar Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Akun'), findsWidgets);
      expect(find.text('Buat Akun FinQuest'), findsOneWidget);
    });

    testWidgets(
      'handles connected state, restore confirmation dialog, 404 message, and logout',
      (WidgetTester tester,
    ) async {
        int backupCalls = 0;
        int restoreCalls = 0;
        int logoutCalls = 0;
        bool throw404OnRestore = false;

        final UserSession session = UserSession(
          id: 1,
          displayName: 'Pahlawan Hemat',
          email: 'budi@finquest.test',
          lastBackedUpAt: DateTime(2026, 11, 25, 13, 5),
        );

        await tester.pumpWidget(
          wrapScreen(
            Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CloudSyncCard(
                  session: session,
                  onBackup: () async {
                    backupCalls += 1;
                  },
                  onRestore: () async {
                    restoreCalls += 1;
                    if (throw404OnRestore) {
                      throw const ApiException(
                        'Belum ada cadangan di server.',
                        statusCode: 404,
                      );
                    }
                  },
                  onLogout: () async {
                    logoutCalls += 1;
                  },
                ),
              ),
            ),
          ),
        );

        expect(find.text('Pahlawan Hemat'), findsOneWidget);
        expect(find.text('Terhubung'), findsOneWidget);
        expect(find.text('budi@finquest.test'), findsOneWidget);
        expect(
          find.text('Terakhir dicadangkan: 25/11/2026 13:05'),
          findsOneWidget,
        );

        await tester.tap(find.text('Cadangkan ke Server'));
        await tester.pumpAndSettle();
        expect(backupCalls, 1);
        expect(find.text('Data berhasil dicadangkan ke server.'), findsOneWidget);

        await tester.tap(find.text('Pulihkan dari Server'));
        await tester.pumpAndSettle();
        expect(find.text('Pulihkan dari Server?'), findsOneWidget);

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(restoreCalls, 0);

        throw404OnRestore = true;
        await tester.tap(find.text('Pulihkan dari Server'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pulihkan'));
        await tester.pumpAndSettle();
        expect(restoreCalls, 1);
        expect(find.text('Belum ada cadangan di server.'), findsOneWidget);

        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();
        expect(logoutCalls, 1);
      },
    );
  });
}

import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/user_session.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/profile/profile_screen.dart';
import 'package:finquest/screens/profile/widgets/cloud_sync_card.dart';
import 'package:finquest/screens/settings/settings_screen.dart';
import 'package:finquest/screens/widgets/tab_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

Future<GameStore> _createStore({UserSession? session}) async {
  final authApi = FakeAuthApiService()..sessionToReturn = session;
  final store = GameStore(
    databaseHelper: FakeDatabaseHelper(),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(session == null ? null : 'valid-token'),
    authApiService: authApi,
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  return store;
}

Widget _wrapWithThemeSelector(GameStore store, Widget home, {Key? key}) {
  return ChangeNotifierProvider<GameStore>.value(
    value: store,
    child: Selector<GameStore, ThemeMode>(
      selector: (_, s) => s.themeMode,
      builder: (_, themeMode, _) => MaterialApp(
        key: key,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: home,
      ),
    ),
  );
}

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'ProfileScreen uses unified TabPageHeader with Settings button and hides reminder/cloud sync',
    (tester) async {
      _setPhoneViewport(tester);
      final store = await _createStore();

      for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
        await store.updateThemeMode(mode);
        await tester.pumpWidget(
          _wrapWithThemeSelector(
            store,
            const ProfileScreen(),
            key: ValueKey<ThemeMode>(mode),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('Halo, Pahlawan Hemat'), findsOneWidget);
        expect(find.text('Toko & Profil'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TabPageHeader),
            matching: find.text('${store.gameState.gold}'),
          ),
          findsOneWidget,
        );
        expect(find.byTooltip('Pengaturan'), findsOneWidget);
        expect(find.byTooltip('Menu Pahlawan'), findsNothing);
        expect(find.text('Pengingat Harian (20:00 WIB)'), findsNothing);
        expect(find.byType(CloudSyncCard), findsNothing);

        await tester.tap(find.byTooltip('Pengaturan'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('Tema Tampilan'), findsOneWidget);
        expect(find.text('Sistem'), findsOneWidget);
        expect(find.text('Terang'), findsOneWidget);
        expect(find.text('Gelap'), findsOneWidget);
        expect(find.text('Pengingat Harian (20:00 WIB)'), findsOneWidget);
        expect(find.byType(CloudSyncCard), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'SettingsScreen switches ThemeMode (Sistem/Terang/Gelap) and renders Guest & Connected CloudSyncCard',
    (tester) async {
      _setPhoneViewport(tester);

      // Guest state
      final guestStore = await _createStore();
      await tester.pumpWidget(
        _wrapWithThemeSelector(guestStore, const SettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(guestStore.themeMode, ThemeMode.system);
      expect(find.text('Masuk'), findsOneWidget);

      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(guestStore.themeMode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Terang'));
      await tester.pumpAndSettle();
      expect(guestStore.themeMode, ThemeMode.light);
      expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.light,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Sistem'));
      await tester.pumpAndSettle();
      expect(guestStore.themeMode, ThemeMode.system);
      expect(tester.takeException(), isNull);

      // Connected state
      final connectedStore = await _createStore(
        session: UserSession(
          id: 1,
          displayName: 'Anton',
          email: 'anton@mail.com',
          lastBackedUpAt: DateTime(2026, 12, 29, 16, 23),
        ),
      );
      await tester.pumpWidget(
        _wrapWithThemeSelector(connectedStore, const SettingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Anton'), findsOneWidget);
      expect(find.text('Terhubung'), findsOneWidget);
      expect(find.text('Cadangkan ke Server'), findsOneWidget);
      expect(find.text('Pulihkan dari Server'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
    },
  );
}

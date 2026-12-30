import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/wallet.dart';
import 'package:finquest/providers/game_store.dart';
import 'package:finquest/screens/arena/widgets/inline_transaction_form.dart';
import 'package:finquest/screens/wallet/wallet_list_screen.dart';
import 'package:finquest/screens/wallet/widgets/wallet_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

Future<GameStore> _createStore({List<Wallet>? wallets}) async {
  final store = GameStore(
    databaseHelper: FakeDatabaseHelper(initialWallets: wallets),
    notificationService: FakeNotificationService(),
    tokenStorage: FakeTokenStorage(),
    authApiService: FakeAuthApiService(),
    syncApiService: FakeSyncApiService(),
  );
  await store.init();
  return store;
}

Widget _wrap(GameStore store, Widget child, {ThemeData? theme}) {
  return ChangeNotifierProvider<GameStore>.value(
    value: store,
    child: MaterialApp(theme: theme ?? AppTheme.light, home: child),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets('WalletListScreen creates and edits a wallet', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final store = await _createStore();
    await tester.pumpWidget(_wrap(store, const WalletListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Dompet Utama'), findsOneWidget);
    expect(find.text('1/10 Limit'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah Dompet'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Dompet / Rekening'),
      'BCA Tabungan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Saldo Awal'),
      '150000',
    );
    await tester.ensureVisible(find.text('Tambah Dompet'));
    await tester.tap(find.text('Tambah Dompet'));
    await tester.pumpAndSettle();

    expect(store.wallets.length, 2);
    expect(find.text('BCA Tabungan'), findsOneWidget);
    expect(find.text('2/10 Limit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'WalletFormSheet handles 360x640 with keyboard open without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);

      final store = await _createStore();
      await tester.pumpWidget(
        _wrap(
          store,
          const Scaffold(body: WalletFormSheet()),
          theme: AppTheme.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tambah Dompet / Rekening'), findsOneWidget);
      expect(find.text('Sertakan di Saldo Utama'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'InlineTransactionForm selects wallet and warns when expense makes balance negative',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = await _createStore(
        wallets: [
          Wallet.defaultWallet(),
          const Wallet(
            id: 'gopay',
            name: 'GoPay',
            initialBalance: 10000,
            icon: WalletIcon.ewallet,
            color: WalletColor.teal,
            includeInTotal: true,
            sortOrder: 1,
          ),
        ],
      );

      await tester.pumpWidget(
        _wrap(
          store,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: InlineTransactionForm(
                onSavingCompleted: (_) {},
                onExpenseCompleted: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dompet Utama'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GoPay'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengeluaran'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, '25000');
      await tester.pumpAndSettle();

      expect(find.textContaining('akan minus'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Catat Pengeluaran'));
      await tester.tap(find.text('Catat Pengeluaran'));
      await tester.pumpAndSettle();

      expect(store.balanceForWallet('gopay'), -15000);
      expect(store.transactions.first.walletId, 'gopay');
    },
  );
}

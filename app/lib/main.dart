import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/game_store.dart';
import 'screens/main_navigation_screen.dart';
import 'services/auth_api_service.dart';
import 'services/database_helper.dart';
import 'services/notification_service.dart';
import 'services/sync_api_service.dart';
import 'services/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Plus Jakarta Sans is bundled in assets/google_fonts/ so typography works
  // in airplane mode (NFR2); never fetch fonts over the network at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  await initializeDateFormatting('id_ID', null);

  final databaseHelper = DatabaseHelper();
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    FinQuestApp(
      databaseHelper: databaseHelper,
      notificationService: notificationService,
    ),
  );
}

class FinQuestApp extends StatelessWidget {
  const FinQuestApp({
    super.key,
    required this.databaseHelper,
    required this.notificationService,
    this.tokenStorage,
    this.authApiService,
    this.syncApiService,
  });

  final DatabaseHelper databaseHelper;
  final NotificationService notificationService;
  final TokenStorage? tokenStorage;
  final AuthApiService? authApiService;
  final SyncApiService? syncApiService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameStore(
        databaseHelper: databaseHelper,
        notificationService: notificationService,
        tokenStorage: tokenStorage,
        authApiService: authApiService,
        syncApiService: syncApiService,
      )..init(),
      child: Selector<GameStore, ThemeMode>(
        selector: (_, store) => store.themeMode,
        builder: (_, themeMode, _) => MaterialApp(
          title: 'FinQuest: Pahlawan Finansial',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: const MainNavigationScreen(),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/game_store.dart';
import 'screens/main_navigation_screen.dart';
import 'services/database_helper.dart';
import 'services/notification_service.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final databaseHelper = DatabaseHelper();
  final notificationService = NotificationService();
  await notificationService.init();
  final syncService = MockSyncService();

  runApp(
    FinQuestApp(
      databaseHelper: databaseHelper,
      notificationService: notificationService,
      syncService: syncService,
    ),
  );
}

class FinQuestApp extends StatelessWidget {
  const FinQuestApp({
    super.key,
    required this.databaseHelper,
    required this.notificationService,
    required this.syncService,
  });

  final DatabaseHelper databaseHelper;
  final NotificationService notificationService;
  final SyncService syncService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameStore(
        databaseHelper: databaseHelper,
        notificationService: notificationService,
        syncService: syncService,
      )..init(),
      child: MaterialApp(
        title: 'FinQuest: Pahlawan Finansial',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const MainNavigationScreen(),
      ),
    );
  }
}

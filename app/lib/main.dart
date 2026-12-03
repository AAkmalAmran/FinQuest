import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_navigation_screen.dart';
import 'state/game_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final GameStore store = GameStore()..init();
  runApp(FinQuestApp(store: store));
}

class FinQuestApp extends StatelessWidget {
  const FinQuestApp({required this.store, super.key});

  final GameStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinQuest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: MainNavigationScreen(store: store),
    );
  }
}

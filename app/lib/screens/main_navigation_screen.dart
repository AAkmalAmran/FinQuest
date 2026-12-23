import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_rules.dart';
import '../providers/game_store.dart';
import 'arena/arena_screen.dart';
import 'profile/profile_screen.dart';
import 'quest/quest_screen.dart';

/// App shell (FR1): 3-tab Material 3 `NavigationBar` with an `IndexedStack`,
/// a remaining-quest badge, and a daily rollover check on app resume.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    ArenaScreen(),
    QuestScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<GameStore>().checkDailyRollover();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final claimsToday = context.select<GameStore, int>(
      (s) => s.claimsTodayCount,
    );
    final questsLeft = (GameRules.maxQuestClaimsPerDay - claimsToday).clamp(
      0,
      GameRules.maxQuestClaimsPerDay,
    );

    Widget questIcon(IconData icon) => Badge(
      isLabelVisible: questsLeft > 0,
      backgroundColor: scheme.primary,
      textColor: scheme.onPrimary,
      label: Text('$questsLeft'),
      child: Icon(icon),
    );

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Arena',
          ),
          NavigationDestination(
            icon: questIcon(Icons.auto_stories_outlined),
            selectedIcon: questIcon(Icons.auto_stories),
            label: 'Quest & Berita',
            tooltip: questsLeft > 0
                ? 'Quest & Berita, $questsLeft misi tersisa hari ini'
                : 'Quest & Berita, misi hari ini selesai',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Toko & Profil',
          ),
        ],
      ),
    );
  }
}

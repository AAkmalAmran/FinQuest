import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_rules.dart';
import '../providers/game_store.dart';
import 'arena/arena_screen.dart';
import 'history/history_screen.dart';
import 'profile/profile_screen.dart';
import 'quest/quest_screen.dart';
import 'widgets/finquest_bottom_nav_bar.dart';

/// App shell (FR1): 4-tab bottom bar with a centered quick-add button,
/// an `IndexedStack`, a pending-quest dot, and daily rollover on resume.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  int _focusRequestTick = 0;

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

  void _onSelectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _onQuickAdd() {
    setState(() {
      _currentIndex = 0;
      _focusRequestTick++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasPendingQuest = context.select<GameStore, bool>(
      (s) => s.claimsTodayCount < GameRules.maxQuestClaimsPerDay,
    );

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          ArenaScreen(focusRequestTick: _focusRequestTick),
          const HistoryScreen(),
          const QuestScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: FinQuestBottomNavBar(
        selectedIndex: _currentIndex,
        hasPendingQuest: hasPendingQuest,
        onSelectTab: _onSelectTab,
        onQuickAdd: _onQuickAdd,
      ),
    );
  }
}

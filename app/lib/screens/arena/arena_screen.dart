import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/game_results.dart';
import '../../models/game_state.dart';
import '../../models/monster.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import 'widgets/arena_dialogs.dart';
import 'widgets/arena_hint_banner.dart';
import 'widgets/hero_status_card.dart';
import 'widgets/inline_transaction_form.dart';
import 'widgets/monster_battle_card.dart';
import 'widgets/monster_picker_sheet.dart';

/// Arena tab (default start screen): hero status, monster battle stage,
/// and the inline saving/expense form (FR1–FR4).
class ArenaScreen extends StatefulWidget {
  const ArenaScreen({super.key});

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  String? _battleFeedback;
  bool _feedbackPositive = true;
  int _shakeTick = 0;
  Timer? _feedbackTimer;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _showBattleFeedback(String text, {required bool isPositive}) {
    _feedbackTimer?.cancel();
    setState(() {
      _battleFeedback = text;
      _feedbackPositive = isPositive;
      _shakeTick++;
    });
    _feedbackTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _battleFeedback = null);
    });
  }

  Future<void> _openMonsterPicker(
    List<Monster> monsters,
    String activeId,
  ) async {
    final selectedId = await showMonsterPickerSheet(
      context,
      monsters: monsters,
      activeId: activeId,
    );
    if (selectedId != null && mounted) {
      await context.read<GameStore>().switchMonster(selectedId);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSavingCompleted(SavingResult result) async {
    if (result.damageDealt > 0) {
      _showBattleFeedback(
        '-${result.damageDealt} HP Monster',
        isPositive: true,
      );
    }
    if (!mounted) return;
    if (result.defeatedMonsterName != null) {
      await showVictoryDialog(context, result);
      return;
    }
    _showSnackBar(
      'Tabungan dicatat! -${result.damageDealt} HP Monster, '
      '+${result.goldEarned} Gold, +${result.expEarned} XP'
      '${result.leveledUp ? " • Naik ke Level ${result.newLevel}!" : ""}',
    );
  }

  Future<void> _onExpenseCompleted(ExpenseResult result) async {
    if (result.hpLost > 0) {
      _showBattleFeedback('Hero -${result.hpLost} HP', isPositive: false);
    }
    if (!mounted) return;
    if (result.leveledDown) {
      await showLevelDownDialog(context, result.newLevel);
      return;
    }
    _showSnackBar(
      result.hpLost > 0
          ? 'Melebihi batas harian! Hero -${result.hpLost} HP'
                '${result.monsterHealed > 0 ? ", Monster +${result.monsterHealed} HP" : ""}'
          : 'Pengeluaran dicatat. Anggaran hari ini masih aman!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final monsters = context.select<GameStore, List<Monster>>(
      (s) => s.monsters,
    );
    final monster = context.select<GameStore, Monster>((s) => s.activeMonster);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FinQuest: Arena Pertarungan'),
        actions: [
          IconButton(
            onPressed: monsters.isEmpty
                ? null
                : () => _openMonsterPicker(monsters, monster.id),
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Ganti Monster',
          ),
        ],
      ),
      body: isLoading
          ? const AppLoadingView(message: 'Menyiapkan Arena...')
          : error != null
          ? AppErrorView(
              message: error,
              onRetry: () => context.read<GameStore>().init(),
            )
          : SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeroStatusCard(state: state),
                    const SizedBox(height: 14),
                    MonsterBattleCard(
                      monster: monster,
                      isAdventureComplete: state.isAdventureComplete,
                      onSwitchMonster: () =>
                          _openMonsterPicker(monsters, monster.id),
                      onRestartAdventure: () =>
                          context.read<GameStore>().restartAdventure(),
                      feedbackText: _battleFeedback,
                      feedbackIsPositive: _feedbackPositive,
                      shakeTick: _shakeTick,
                      monsters: monsters,
                    ),
                    const SizedBox(height: 14),
                    const ArenaHintBanner(),
                    const SizedBox(height: 14),
                    InlineTransactionForm(
                      onSavingCompleted: _onSavingCompleted,
                      onExpenseCompleted: _onExpenseCompleted,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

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
import 'widgets/arena_header.dart';
import 'widgets/arena_skeleton.dart';
import 'widgets/inline_transaction_form.dart';
import 'widgets/monster_battle_card.dart';

/// Arena tab (default start screen): hero header, monster battle stage,
/// and the segmented saving/expense form (FR1–FR4).
class ArenaScreen extends StatefulWidget {
  const ArenaScreen({super.key, this.focusRequestTick = 0});

  final int focusRequestTick;

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  final FocusNode _amountFocusNode = FocusNode();
  final GlobalKey _formSectionKey = GlobalKey();
  String? _battleFeedback;
  bool _feedbackPositive = true;
  int _shakeTick = 0;
  Timer? _feedbackTimer;

  @override
  void didUpdateWidget(ArenaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusRequestTick != oldWidget.focusRequestTick) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _formSectionKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
          );
        }
        _amountFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _amountFocusNode.dispose();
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
      monsters,
      activeId,
    );
    if (selectedId != null && mounted) {
      await context.read<GameStore>().switchMonster(selectedId);
    }
  }

  void _showSnackBar(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _onSavingCompleted(SavingResult result) async {
    if (result.damageDealt > 0) {
      _showBattleFeedback(
        '-${result.damageDealt} HP Monster',
        isPositive: true,
      );
    }
    if (!mounted) return;
    if (result.defeatedMonsterName != null) {
      await showArenaVictoryDialog(context, result);
      return;
    }
    _showSnackBar(
      'Tabungan dicatat! -${result.damageDealt} HP Monster, +${result.goldEarned} Gold, +${result.expEarned} XP'
      '${result.leveledUp ? " • Naik ke Level ${result.newLevel}!" : ""}',
    );
  }

  Future<void> _onExpenseCompleted(ExpenseResult result) async {
    if (result.hpLost > 0) {
      _showBattleFeedback('Hero -${result.hpLost} HP', isPositive: false);
    }
    if (!mounted) return;
    if (result.leveledDown) {
      await showArenaLevelDownDialog(context, result.newLevel);
      return;
    }
    _showSnackBar(
      result.hpLost > 0
          ? 'Melebihi batas harian! Hero -${result.hpLost} HP${result.monsterHealed > 0 ? ", Monster +${result.monsterHealed} HP" : ""}'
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
      body: SafeArea(
        child: isLoading
            ? const ArenaSkeleton()
            : error != null
            ? AppErrorView(
                message: error,
                onRetry: () => context.read<GameStore>().init(),
              )
            : SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ResponsiveBody(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ArenaHeader(state: state),
                      const SizedBox(height: 14),
                      MonsterBattleCard(
                        state: state,
                        monster: monster,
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
                      KeyedSubtree(
                        key: _formSectionKey,
                        child: InlineTransactionForm(
                          amountFocusNode: _amountFocusNode,
                          onSavingCompleted: _onSavingCompleted,
                          onExpenseCompleted: _onExpenseCompleted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

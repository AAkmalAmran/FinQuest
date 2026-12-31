import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../providers/slash_session.dart';
import '../../../widgets/responsive_body.dart';
import '../widgets/quest_reward_dialog.dart';
import 'slash_battle_view.dart';
import 'slash_intro_view.dart';
import 'slash_result_view.dart';

const String slashMonsterAsset = 'assets/images/monster/monster_belanja.png';

/// Tebas Godaan: slash wants, pay for needs, and survive 60 seconds.
class SlashGameScreen extends StatefulWidget {
  const SlashGameScreen({super.key, this.random});

  /// Overrides the deck order in tests.
  final Random? random;

  @override
  State<SlashGameScreen> createState() => _SlashGameScreenState();
}

class _SlashGameScreenState extends State<SlashGameScreen> {
  static const int _tickMs = 100;

  late final AppLifecycleListener _lifecycle;
  SlashSession? _session;
  Timer? _timer;
  SlashFeedback? _feedback;
  int _feedbackTick = 0;
  bool _isPaused = false;

  bool get _isPlaying => _session != null && !_session!.isFinished;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () {
        if (_isPlaying && !_isPaused) _confirmExit();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _session = SlashSession(random: widget.random);
      _feedback = null;
      _isPaused = false;
    });
    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      if (_isPaused) return;
      _apply(_session!.tick(_tickMs));
    });
  }

  void _decide(bool slash) {
    if (_isPaused) return;
    _apply(_session!.decide(slash: slash));
  }

  void _apply(SlashFeedback? feedback) {
    setState(() {
      if (feedback != null) {
        _feedback = feedback;
        _feedbackTick++;
      }
    });
    if (feedback != null) {
      feedback.isPositive
          ? HapticFeedback.lightImpact()
          : HapticFeedback.heavyImpact();
    }
    if (_session!.isFinished) _finish();
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final session = _session!;
    if (session.correct < GameRules.slashMinCorrectForReward) return;
    final store = context.read<GameStore>();
    final result = await store.claimSlashGame(session.rank);
    if (!mounted || !result.success) return;
    await showQuestRewardDialog(
      context,
      result: result,
      stepsUntilChest: GameRules.maxQuestClaimsPerDay - store.claimsTodayCount,
    );
  }

  /// Pauses the round; edge swipes can trigger Back while sliding cards.
  Future<void> _confirmExit() async {
    setState(() => _isPaused = true);
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Permainan Dijeda'),
        content: const Text('Kalau keluar sekarang, ronde ini tidak dihitung.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Main'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (shouldExit ?? false) {
      _timer?.cancel();
      Navigator.of(context).pop();
    } else {
      setState(() => _isPaused = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return PopScope(
      canPop: !_isPlaying,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isPaused) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Tebas Godaan')),
        body: SafeArea(
          child: SingleChildScrollView(
            child: ResponsiveBody(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: session == null
                  ? SlashIntroView(onStart: _start)
                  : session.isFinished
                      ? SlashResultView(session: session, onReplay: _start)
                      : SlashBattleView(
                          session: session,
                          feedback: _feedback,
                          feedbackTick: _feedbackTick,
                          onDecide: _decide,
                        ),
            ),
          ),
        ),
      ),
    );
  }
}

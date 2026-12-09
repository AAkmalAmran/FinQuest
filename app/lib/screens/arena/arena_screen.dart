import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../models/game_state.dart';
import '../../../models/monster.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/responsive_body.dart';
import '../../../widgets/soft_card.dart';
import '../../../widgets/state_view.dart';
import 'widgets/hero_status_card.dart';
import 'widgets/inline_transaction_form.dart';
import 'widgets/monster_battle_card.dart';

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
      if (mounted) {
        setState(() => _battleFeedback = null);
      }
    });
  }

  Future<void> _openMonsterPicker(List<Monster> monsters, String activeId) async {
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final game = theme.extension<GameColors>()!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Pilih Monster Boros', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                ...monsters.map((m) {
                  final isCurrent = m.id == activeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: isCurrent
                          ? scheme.primaryContainer
                          : game.surfaceInput,
                      leading: CircleAvatar(
                        backgroundColor: game.monsterStageBg,
                        child: Image.asset(
                          m.assetImagePath,
                          width: 28,
                          height: 28,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.pest_control_outlined,
                            color: game.monsterHpFill,
                          ),
                        ),
                      ),
                      title: Text(m.name, style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        'HP ${m.currentHp}/${m.maxHp} • ${m.description}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isCurrent
                          ? Icon(Icons.check_circle, color: scheme.primary)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(m.id),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selectedId != null && mounted) {
      await context.read<GameStore>().switchMonster(selectedId);
    }
  }

  Future<void> _onSavingCompleted(SavingResult result) async {
    if (result.damageDealt > 0) {
      _showBattleFeedback('-${result.damageDealt} HP Monster', isPositive: true);
    }
    if (result.defeatedMonsterName != null) {
      await _showVictoryDialog(result);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tabungan dicatat! -${result.damageDealt} HP Monster, +${result.goldEarned} Gold, +${result.expEarned} XP'
            '${result.leveledUp ? " • Naik ke Level ${result.newLevel}!" : ""}',
          ),
        ),
      );
    }
  }

  Future<void> _onExpenseCompleted(ExpenseResult result) async {
    if (result.hpLost > 0) {
      _showBattleFeedback('Hero -${result.hpLost} HP', isPositive: false);
    }
    if (result.leveledDown) {
      await _showLevelDownDialog(result.newLevel);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.hpLost > 0
                ? 'Melebihi batas harian! Hero -${result.hpLost} HP'
                    '${result.monsterHealed > 0 ? ", Monster +${result.monsterHealed} HP" : ""}'
                : 'Pengeluaran dicatat. Anggaran hari ini masih aman!',
          ),
        ),
      );
    }
  }

  Future<void> _showVictoryDialog(SavingResult result) async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: game.goldBadgeText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Kemenangan!',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${result.defeatedMonsterName} berhasil dikalahkan!',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            StatPillBadge(
              label: '+${result.goldEarned} Gold',
              icon: Icons.monetization_on_outlined,
              backgroundColor: game.goldBadgeFill,
              foregroundColor: game.goldBadgeText,
            ),
            const SizedBox(height: 8),
            Text(
              'Total EXP didapat: +${result.expEarned} XP'
              '${result.leveledUp ? "\nNaik ke Level ${result.newLevel}!" : ""}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              result.adventureCompleted
                  ? 'Lanjutkan'
                  : 'Lawan Monster Berikutnya',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLevelDownDialog(int newLevel) async {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.heart_broken_outlined, color: game.monsterHpText),
            const SizedBox(width: 8),
            const Expanded(child: Text('HP Pahlawan Habis!')),
          ],
        ),
        content: Text(
          'Pengeluaran berlebih membuat HP mencapai 0. Pahlawan bangkit kembali dengan 100 HP pada Level $newLevel. Ayo jaga anggaran harian!',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final monsters = context.select<GameStore, List<Monster>>((s) => s.monsters);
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
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 20,
                                color: scheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Catat tabungan untuk menyerang Monster Boros!',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (state.attackBuff > 0) ...[
                                const SizedBox(width: 8),
                                StatPillBadge(
                                  label: '+${state.attackBuff} Buff ATK',
                                  icon: Icons.bolt,
                                  backgroundColor: game.buffBadgeFill,
                                  foregroundColor: game.buffBadgeText,
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                        ),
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

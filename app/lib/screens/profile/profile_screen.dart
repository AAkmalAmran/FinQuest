import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/budget.dart';
import '../../models/game_state.dart';
import '../../models/transaction_item.dart';
import '../../models/user_session.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import '../history/history_screen.dart';
import '../history/transaction_detail_screen.dart';
import 'widgets/budget_settings_sheet.dart';
import 'widgets/cloud_sync_card.dart';
import 'widgets/edit_hero_name_dialog.dart';
import 'widgets/equipment_shop_section.dart';
import 'widgets/profile_budget_summary_card.dart';
import 'widgets/profile_hero_card.dart';
import 'widgets/profile_recent_transactions_card.dart';
import 'widgets/profile_reminder_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUpdatingName = false;
  bool _isReminderDialogOpen = false;
  bool _isTogglingReminder = false;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editHeroName(String currentName) async {
    if (_isUpdatingName) return;
    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => EditHeroNameDialog(initialName: currentName),
    );
    if (updatedName == null || !mounted || updatedName == currentName) return;

    setState(() => _isUpdatingName = true);
    try {
      await context.read<GameStore>().updateHeroName(updatedName);
      _showSnack('Nama pahlawan diperbarui menjadi $updatedName.');
    } catch (_) {
      _showSnack('Gagal memperbarui nama pahlawan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isUpdatingName = false);
    }
  }

  Future<void> _openBudgetSettings(List<Budget> budgets) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BudgetSettingsSheet(budgets: budgets),
    );
    if (saved == true) _showSnack('Batas anggaran harian diperbarui.');
  }

  Future<void> _handleReminderToggle(bool value) async {
    if (_isTogglingReminder || _isReminderDialogOpen) return;
    if (value) {
      setState(() => _isReminderDialogOpen = true);
      final bool? proceed;
      try {
        proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Aktifkan Pengingat 20:00 WIB?'),
            content: const Text(
              'FinQuest akan meminta izin notifikasi untuk mengingatkanmu mencatat tabungan dan pengeluaran setiap hari sekitar pukul 20:00 WIB.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Nanti Saja'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Izinkan'),
              ),
            ],
          ),
        );
      } finally {
        if (mounted) setState(() => _isReminderDialogOpen = false);
      }
      if (proceed != true || !mounted) return;
    }

    setState(() => _isTogglingReminder = true);
    try {
      final success = await context.read<GameStore>().toggleReminder(value);
      if (value && !success) {
        _showSnack(
          'Izin notifikasi ditolak. Pengingat dimatikan; fitur lain tetap normal.',
        );
      } else {
        _showSnack(
          value
              ? 'Pengingat harian sekitar pukul 20:00 WIB aktif.'
              : 'Pengingat harian dimatikan.',
        );
      }
    } catch (_) {
      _showSnack('Gagal mengatur pengingat harian. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isTogglingReminder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final budgets = context.select<GameStore, List<Budget>>((s) => s.budgets);
    final recentTransactions = context.select<GameStore, List<TransactionItem>>(
      (s) => s.transactions.take(5).toList(),
    );
    final todaySpent = context.select<GameStore, Map<ExpenseCategory, int>>(
      (s) => s.todaySpentByCategory,
    );
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);
    final session = context.select<GameStore, UserSession?>((s) => s.session);

    return Scaffold(
      appBar: AppBar(title: const Text('Toko & Profil Pahlawan')),
      body: isLoading
          ? const AppLoadingView(message: 'Memuat profil...')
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
                        ProfileHeroCard(
                          state: state,
                          isUpdatingName: _isUpdatingName,
                          onEditName: () => _editHeroName(state.heroName),
                        ),
                        const SizedBox(height: 16),
                        const EquipmentShopSection(),
                        const SizedBox(height: 8),
                        ProfileRecentTransactionsCard(
                          transactions: recentTransactions,
                          onSeeAll: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const HistoryScreen(),
                            ),
                          ),
                          onTapTransaction: (tx) => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  TransactionDetailScreen(transaction: tx),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ProfileBudgetSummaryCard(
                          budgets: budgets,
                          todaySpent: todaySpent,
                          totalSaving: totalSaving,
                          totalExpense: totalExpense,
                          onEditBudgets: () => _openBudgetSettings(budgets),
                        ),
                        const SizedBox(height: 14),
                        ProfileReminderCard(
                          enabled: state.reminderEnabled,
                          isToggling: _isTogglingReminder,
                          onChanged: _handleReminderToggle,
                        ),
                        const SizedBox(height: 14),
                        CloudSyncCard(
                          session: session,
                          onLogin: (email, password) =>
                              context.read<GameStore>().login(email, password),
                          onRegister: (name, email, password) =>
                              context.read<GameStore>().register(
                                    name,
                                    email,
                                    password,
                                  ),
                          onBackup: () =>
                              context.read<GameStore>().backupToCloud(),
                          onRestore: () =>
                              context.read<GameStore>().restoreFromCloud(),
                          onLogout: () => context.read<GameStore>().logout(),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

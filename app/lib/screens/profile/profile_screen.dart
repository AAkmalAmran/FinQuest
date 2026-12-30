import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/budget.dart';
import '../../models/game_state.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import '../widgets/tab_page_header.dart';
import 'widgets/budget_settings_sheet.dart';
import 'widgets/edit_hero_name_dialog.dart';
import 'widgets/equipment_shop_section.dart';
import 'widgets/profile_budget_summary_card.dart';
import 'widgets/profile_hero_card.dart';
import 'widgets/profile_skeleton.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUpdatingName = false;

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

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final budgets = context.select<GameStore, List<Budget>>((s) => s.budgets);
    final todaySpent = context.select<GameStore, Map<ExpenseCategory, int>>(
      (s) => s.todaySpentByCategory,
    );
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);

    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? const ProfileSkeleton()
            : error != null
                ? AppErrorView(
                    message: error,
                    onRetry: () => context.read<GameStore>().init(),
                  )
                : SingleChildScrollView(
                    child: ResponsiveBody(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TabPageHeader(
                            title: 'Toko & Profil',
                            state: state,
                            useSettingsAction: true,
                          ),
                          const SizedBox(height: 14),
                          ProfileHeroCard(
                            state: state,
                            isUpdatingName: _isUpdatingName,
                            onEditName: () => _editHeroName(state.heroName),
                          ),
                          const SizedBox(height: 16),
                          const EquipmentShopSection(),
                          const SizedBox(height: 16),
                          ProfileBudgetSummaryCard(
                            budgets: budgets,
                            todaySpent: todaySpent,
                            totalSaving: totalSaving,
                            totalExpense: totalExpense,
                            onEditBudgets: () => _openBudgetSettings(budgets),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/budget.dart';
import '../../models/game_state.dart';
import '../../models/transaction_item.dart';
import '../../models/user_session.dart';
import '../../providers/game_rules.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/hero_avatar.dart';
import '../../widgets/hp_bar.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_view.dart';
import '../history/history_screen.dart';
import '../history/transaction_detail_screen.dart';
import 'widgets/budget_settings_sheet.dart';
import 'widgets/cloud_sync_card.dart';
import 'widgets/equipment_shop_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editHeroName(BuildContext context, String currentName) async {
    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditHeroNameDialog(initialName: currentName),
    );

    if (updatedName != null && context.mounted) {
      await context.read<GameStore>().updateHeroName(updatedName);
    }
  }

  Future<void> _openBudgetSettings(
    BuildContext context,
    List<Budget> budgets,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BudgetSettingsSheet(budgets: budgets),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batas anggaran harian diperbarui.')),
      );
    }
  }

  Future<void> _handleReminderToggle(BuildContext context, bool value) async {
    final store = context.read<GameStore>();
    if (value) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Aktifkan Pengingat 20:00 WIB?'),
          content: const Text(
            'FinQuest akan meminta izin notifikasi untuk mengingatkanmu mencatat tabungan dan pengeluaran setiap pukul 20:00 WIB.',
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
      if (proceed != true || !context.mounted) return;
    }

    final success = await store.toggleReminder(value);
    if (!context.mounted) return;

    if (value && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Izin notifikasi ditolak. Pengingat dimatikan; fitur lain tetap normal.',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Pengingat harian pukul 20:00 WIB aktif.'
                : 'Pengingat harian dimatikan.',
          ),
        ),
      );
    }
  }

  void _openHistoryScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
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
    final budgets = context.select<GameStore, List<Budget>>((s) => s.budgets);
    final recentTransactions = context.select<GameStore, List<TransactionItem>>(
      (s) => s.transactions.take(5).toList(),
    );
    final todaySpent =
        context.select<GameStore, Map<ExpenseCategory, int>>(
          (s) => s.todaySpentByCategory,
        );
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);
    final session = context.select<GameStore, UserSession?>((s) => s.session);

    final healthLabel =
        GameRules.financialHealthLabel(totalSaving, totalExpense);
    final healthRatio =
        GameRules.financialHealthRatio(totalSaving, totalExpense);
    final (healthBg, healthFg) = switch (healthLabel) {
      'Sehat' => (scheme.primaryContainer, game.heroHpText),
      'Waspada' => (game.buffBadgeFill, game.buffBadgeText),
      _ => (scheme.errorContainer, game.monsterHpText),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toko & Profil Pahlawan'),
      ),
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
                        SoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  HeroAvatar(
                                    equippedArmorId: state.equippedArmor,
                                    equippedHeadgearId: state.equippedHeadgear,
                                    equippedWeaponId: state.equippedWeapon,
                                    size: 64,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                state.heroName,
                                                style:
                                                    theme.textTheme.titleMedium,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () => _editHeroName(
                                                context,
                                                state.heroName,
                                              ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 18,
                                              ),
                                              tooltip: 'Ubah Nama',
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
                                        ),
                                        Text(
                                          'Level ${state.level} • Finansial Warrior',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _HeroStatColumn(
                                      icon: Icons.monetization_on_outlined,
                                      bgColor: game.goldBadgeFill,
                                      fgColor: game.goldBadgeText,
                                      value: '${state.gold}',
                                      label: 'Koin Emas',
                                    ),
                                  ),
                                  Expanded(
                                    child: _HeroStatColumn(
                                      icon: Icons.bolt,
                                      bgColor: game.buffBadgeFill,
                                      fgColor: game.buffBadgeText,
                                      value: '+${state.equipmentBonusAtk}',
                                      label: 'Bonus ATK',
                                    ),
                                  ),
                                  Expanded(
                                    child: _HeroStatColumn(
                                      icon: Icons.shield_outlined,
                                      bgColor: game.xpBadgeFill,
                                      fgColor: game.xpBadgeText,
                                      value: '${state.shieldPercent}%',
                                      label: 'Proteksi Tameng',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              HpBar(
                                label: 'HP Hero',
                                current: state.hp,
                                max: state.maxHp,
                                fillColor: game.heroHpFill,
                                labelColor: game.heroHpText,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const EquipmentShopSection(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Riwayat Transaksi Terakhir',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openHistoryScreen(context),
                              child: const Text('Lihat Semua >'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SoftCard(
                          child: recentTransactions.isEmpty
                              ? Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    'Belum ada transaksi yang dicatat. Pergilah ke Arena dan catat tabunganmu!',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              : Column(
                                  children: List.generate(
                                    recentTransactions.length,
                                    (index) {
                                      final tx = recentTransactions[index];
                                      final isSaving =
                                          tx.type == TransactionType.saving;
                                      return Column(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      TransactionDetailScreen(
                                                    transaction: tx,
                                                  ),
                                                ),
                                              );
                                            },
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 6,
                                              ),
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 18,
                                                    backgroundColor: isSaving
                                                        ? scheme
                                                            .primaryContainer
                                                        : scheme.errorContainer,
                                                    child: Icon(
                                                      isSaving
                                                          ? Icons.arrow_upward
                                                          : (tx.category
                                                                  ?.icon ??
                                                              Icons
                                                                  .arrow_downward),
                                                      size: 16,
                                                      color: isSaving
                                                          ? scheme
                                                              .onPrimaryContainer
                                                          : scheme
                                                              .onErrorContainer,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          tx.description,
                                                          style: theme.textTheme
                                                              .titleSmall,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                        Text(
                                                          formatDate(tx.date),
                                                          style: theme.textTheme
                                                              .bodySmall,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${isSaving ? "+" : "-"}${formatRupiah(tx.amount)}',
                                                    style: tabularStyle(
                                                      theme.textTheme.labelLarge
                                                          ?.copyWith(
                                                        color: isSaving
                                                            ? game.heroHpText
                                                            : game
                                                                .monsterHpText,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          if (index <
                                              recentTransactions.length - 1)
                                            Divider(
                                              height: 8,
                                              color: game.outlineSubtle,
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),
                        SoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Anggaran Harian',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  StatPillBadge(
                                    label: healthLabel,
                                    backgroundColor: healthBg,
                                    foregroundColor: healthFg,
                                    compact: true,
                                  ),
                                  const SizedBox(width: 4),
                                  TextButton(
                                    onPressed: () =>
                                        _openBudgetSettings(context, budgets),
                                    child: const Text('Atur Batas'),
                                  ),
                                ],
                              ),
                              Text(
                                'Rasio Tabungan: ${(healthRatio * 100).round()}% • ${formatRupiah(totalSaving)} ditabung',
                                style: tabularStyle(theme.textTheme.bodySmall),
                              ),
                              const SizedBox(height: 12),
                              ...ExpenseCategory.values.map((category) {
                                final budget = budgets.firstWhere(
                                  (b) => b.category == category,
                                  orElse: () => Budget(
                                    category: category,
                                    dailyLimit: category.defaultLimit,
                                  ),
                                );
                                final spent = todaySpent[category] ?? 0;
                                final ratio = budget.dailyLimit <= 0
                                    ? 0.0
                                    : (spent / budget.dailyLimit)
                                        .clamp(0.0, 1.0);
                                final isOver = spent > budget.dailyLimit;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            category.icon,
                                            size: 16,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              category.label,
                                              style: theme.textTheme.labelLarge,
                                            ),
                                          ),
                                          Text(
                                            '${formatRupiah(spent)} / ${formatRupiah(budget.dailyLimit)}',
                                            style: tabularStyle(
                                              theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: isOver
                                                    ? game.monsterHpText
                                                    : scheme.onSurfaceVariant,
                                                fontWeight: isOver
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: Container(
                                          height: 8,
                                          color: game.progressTrack,
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: FractionallySizedBox(
                                              widthFactor: ratio,
                                              heightFactor: 1,
                                              child: ColoredBox(
                                                color: isOver
                                                    ? game.monsterHpFill
                                                    : scheme.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SoftCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: SwitchListTile(
                            value: state.reminderEnabled,
                            onChanged: (val) =>
                                _handleReminderToggle(context, val),
                            secondary: CircleAvatar(
                              radius: 18,
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(
                                Icons.notifications_active_outlined,
                                size: 18,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            title: const Text('Pengingat Harian (20:00 WIB)'),
                            subtitle: const Text(
                              'Ingatkan catat tabungan & pengeluaran setiap malam',
                            ),
                          ),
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

class _HeroStatColumn extends StatelessWidget {
  const _HeroStatColumn({
    required this.icon,
    required this.bgColor,
    required this.fgColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color bgColor;
  final Color fgColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: bgColor,
          child: Icon(icon, size: 18, color: fgColor),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: tabularStyle(
            theme.textTheme.titleSmall?.copyWith(color: fgColor),
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _EditHeroNameDialog extends StatefulWidget {
  const _EditHeroNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditHeroNameDialog> createState() => _EditHeroNameDialogState();
}

class _EditHeroNameDialogState extends State<_EditHeroNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama Pahlawan'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Nama Pahlawan'),
          validator: Validators.validateDisplayName,
          autofocus: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

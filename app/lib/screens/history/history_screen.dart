import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/game_state.dart';
import '../../models/transaction_item.dart';
import '../../models/wallet.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import '../widgets/tab_page_header.dart';
import 'transaction_detail_screen.dart';
import 'widgets/history_skeleton.dart';
import 'widgets/history_summary_card.dart';
import 'widgets/transaction_list_tile.dart';

enum _HistoryFilter { all, saving, expense }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  void _showUndoSnackBar(TransactionItem deletedItem) {
    final store = context.read<GameStore>();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Transaksi "${deletedItem.description}" dihapus.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => store.restoreTransaction(deletedItem),
          ),
        ),
      );
  }

  Future<void> _openDetail(TransactionItem item) async {
    final deletedItem = await Navigator.of(context).push<TransactionItem>(
      MaterialPageRoute(builder: (_) => TransactionDetailScreen(transaction: item)),
    );
    if (!mounted || deletedItem == null) return;
    _showUndoSnackBar(deletedItem);
  }

  Future<void> _confirmAndDelete(TransactionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text(
          'Transaksi akan dihapus dari riwayat dan anggaran hari ini. Efek pertarungan RPG sebelumnya tidak dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<GameStore>().deleteTransaction(item);
    if (!mounted) return;
    _showUndoSnackBar(item);
  }

  Widget _buildFilterChip(String label, _HistoryFilter value, Color selectedColor) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      selectedColor: selectedColor,
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final rawTransactions = context.select<GameStore, List<TransactionItem>>((s) => s.transactions);
    final wallets = context.select<GameStore, List<Wallet>>((s) => s.wallets);
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);
    final walletNameById = {for (final w in wallets) w.id: w.name};
    final fallbackWalletName = wallets.isNotEmpty ? wallets.first.name : Wallet.defaultWallet().name;

    final recent = List<TransactionItem>.of(rawTransactions)..sort((a, b) => b.date.compareTo(a.date));
    final latest100 = recent.take(100).toList(growable: false);
    final filtered = latest100.where((tx) {
      return switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.saving => tx.type == TransactionType.saving,
        _HistoryFilter.expense => tx.type == TransactionType.expense,
      };
    }).toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: isLoading
            ? const HistorySkeleton()
            : error != null
                ? AppErrorView(message: error, onRetry: () => context.read<GameStore>().init())
                : ResponsiveBody(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TabPageHeader(title: 'Riwayat Transaksi', state: state),
                        const SizedBox(height: 14),
                        HistorySummaryCard(totalSaving: totalSaving, totalExpense: totalExpense),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip('Semua', _HistoryFilter.all, scheme.primaryContainer),
                              const SizedBox(width: 8),
                              _buildFilterChip('Tabungan', _HistoryFilter.saving, scheme.primaryContainer),
                              const SizedBox(width: 8),
                              _buildFilterChip('Pengeluaran', _HistoryFilter.expense, scheme.primaryContainer),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: filtered.isEmpty
                              ? SingleChildScrollView(
                                  child: AppEmptyView(
                                    icon: Icons.receipt_long_outlined,
                                    message: latest100.isEmpty
                                        ? 'Belum ada transaksi. Mulai catat di Arena!'
                                        : 'Tidak ada transaksi untuk filter ini.',
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final tx = filtered[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: TransactionListTile(
                                        transaction: tx,
                                        walletName: walletNameById[tx.walletId] ?? fallbackWalletName,
                                        onTap: () => _openDetail(tx),
                                        onDelete: () => _confirmAndDelete(tx),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

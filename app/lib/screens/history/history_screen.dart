import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/transaction_item.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import 'transaction_detail_screen.dart';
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
            onPressed: () {
              store.restoreTransaction(deletedItem);
            },
          ),
        ),
      );
  }

  Future<void> _openDetail(TransactionItem item) async {
    final deletedItem = await Navigator.of(context).push<TransactionItem>(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transaction: item),
      ),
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
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<GameStore>().deleteTransaction(item);
    if (!mounted) return;
    _showUndoSnackBar(item);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final rawTransactions =
        context.select<GameStore, List<TransactionItem>>((s) => s.transactions);
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);

    final recent = List<TransactionItem>.of(rawTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final latest100 = recent.take(100).toList(growable: false);

    final filtered = latest100.where((tx) {
      return switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.saving => tx.type == TransactionType.saving,
        _HistoryFilter.expense => tx.type == TransactionType.expense,
      };
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
      ),
      body: isLoading
          ? const AppLoadingView(message: 'Memuat riwayat...')
          : error != null
              ? AppErrorView(
                  message: error,
                  onRetry: () => context.read<GameStore>().init(),
                )
              : ResponsiveBody(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HistorySummaryCard(
                        totalSaving: totalSaving,
                        totalExpense: totalExpense,
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('Semua'),
                              selected: _filter == _HistoryFilter.all,
                              selectedColor: scheme.primaryContainer,
                              onSelected: (_) => setState(
                                () => _filter = _HistoryFilter.all,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Tabungan'),
                              selected: _filter == _HistoryFilter.saving,
                              selectedColor: scheme.primaryContainer,
                              onSelected: (_) => setState(
                                () => _filter = _HistoryFilter.saving,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Pengeluaran'),
                              selected: _filter == _HistoryFilter.expense,
                              selectedColor: scheme.primaryContainer,
                              onSelected: (_) => setState(
                                () => _filter = _HistoryFilter.expense,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: filtered.isEmpty
                            ? AppEmptyView(
                                icon: Icons.receipt_long_outlined,
                                message: latest100.isEmpty
                                    ? 'Belum ada transaksi. Mulai catat di Arena!'
                                    : 'Tidak ada transaksi untuk filter ini.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 24,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final tx = filtered[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TransactionListTile(
                                      transaction: tx,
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
    );
  }
}

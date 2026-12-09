import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/transaction_item.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_view.dart';
import 'transaction_detail_screen.dart';

enum _HistoryFilter { all, saving, expense }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  Future<void> _openDetail(TransactionItem item) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transaction: item),
      ),
    );
    if (!mounted || result != 'deleted') return;

    final store = context.read<GameStore>();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Transaksi "${item.description}" dihapus.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () {
              store.restoreTransaction(item);
            },
          ),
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
    final transactions =
        context.select<GameStore, List<TransactionItem>>((s) => s.transactions);
    final totalSaving = context.select<GameStore, int>((s) => s.totalSaving);
    final totalExpense = context.select<GameStore, int>((s) => s.totalExpense);

    final filtered = transactions.where((tx) {
      return switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.saving => tx.type == TransactionType.saving,
        _HistoryFilter.expense => tx.type == TransactionType.expense,
      };
    }).toList();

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
              : Column(
                  children: [
                    ResponsiveBody(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SoftCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total Tabungan',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatRupiah(totalSaving),
                                        style: tabularStyle(
                                          theme.textTheme.titleMedium?.copyWith(
                                            color: game.heroHpText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 36,
                                  color: game.outlineSubtle,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total Pengeluaran',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatRupiah(totalExpense),
                                        style: tabularStyle(
                                          theme.textTheme.titleMedium?.copyWith(
                                            color: game.monsterHpText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? AppEmptyView(
                              icon: Icons.receipt_long_outlined,
                              message: transactions.isEmpty
                                  ? 'Belum ada transaksi. Mulai catat di Arena!'
                                  : 'Tidak ada transaksi untuk filter ini.',
                            )
                          : Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 600),
                                child: ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final tx = filtered[index];
                                    final isSaving =
                                        tx.type == TransactionType.saving;
                                    final amountColor = isSaving
                                        ? game.heroHpText
                                        : game.monsterHpText;
                                    final sign = isSaving ? '+' : '-';

                                    return InkWell(
                                      onTap: () => _openDetail(tx),
                                      borderRadius: BorderRadius.circular(18),
                                      child: SoftCard(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 22,
                                              backgroundColor: isSaving
                                                  ? scheme.primaryContainer
                                                  : scheme.errorContainer,
                                              child: Icon(
                                                isSaving
                                                    ? Icons.arrow_upward
                                                    : (tx.category?.icon ??
                                                        Icons.arrow_downward),
                                                color: isSaving
                                                    ? scheme.onPrimaryContainer
                                                    : scheme.onErrorContainer,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    tx.description,
                                                    style: theme
                                                        .textTheme.titleSmall,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${isSaving ? "Tabungan" : tx.category?.label ?? "Pengeluaran"} • ${formatDate(tx.date)}',
                                                    style: theme
                                                        .textTheme.bodySmall,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '$sign${formatRupiah(tx.amount)}',
                                              style: tabularStyle(
                                                theme.textTheme.labelLarge
                                                    ?.copyWith(
                                                  color: amountColor,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }
}

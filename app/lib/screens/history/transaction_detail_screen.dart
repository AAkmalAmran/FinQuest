import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/transaction_item.dart';
import '../../models/wallet.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/soft_card.dart';
import 'transaction_edit_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  final TransactionItem transaction;

  Future<void> _confirmDelete(
    BuildContext context,
    TransactionItem current,
  ) async {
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

    if (confirmed != true || !context.mounted) return;
    await context.read<GameStore>().deleteTransaction(current);
    if (!context.mounted) return;
    Navigator.of(context).pop(current);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final current = context.select<GameStore, TransactionItem>(
      (store) => store.transactions.firstWhere(
        (tx) => tx.id == transaction.id,
        orElse: () => transaction,
      ),
    );
    final wallet = context.select<GameStore, Wallet>(
      (store) => store.walletById(current.walletId),
    );
    final isSaving = current.type == TransactionType.saving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatPillBadge(
                      label: current.type.label,
                      backgroundColor: isSaving
                          ? scheme.primaryContainer
                          : scheme.errorContainer,
                      foregroundColor: isSaving
                          ? scheme.onPrimaryContainer
                          : scheme.onErrorContainer,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${isSaving ? "+" : "-"}${formatRupiah(current.amount)}',
                      style: tabularStyle(
                        theme.textTheme.headlineMedium?.copyWith(
                          color:
                              isSaving ? game.heroHpText : game.monsterHpText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      label: 'Deskripsi',
                      value: current.description,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      label: 'Tipe',
                      value: current.type.label,
                    ),
                    const SizedBox(height: 10),
                    if (!isSaving && current.category != null) ...[
                      _DetailRow(
                        label: 'Kategori',
                        value: current.category!.label,
                      ),
                      const SizedBox(height: 10),
                    ],
                    _DetailRow(
                      label: 'Dompet',
                      value: wallet.name,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      label: 'Tanggal & Waktu',
                      value: formatDate(current.date),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context, current),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: game.monsterHpText,
                        side: BorderSide(
                          color: game.monsterHpText,
                          width: 1.5,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TransactionEditScreen(transaction: current),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Ubah'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

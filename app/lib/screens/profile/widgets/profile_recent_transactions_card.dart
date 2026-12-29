import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/transaction_item.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class ProfileRecentTransactionsCard extends StatelessWidget {
  const ProfileRecentTransactionsCard({
    super.key,
    required this.transactions,
    required this.onSeeAll,
    required this.onTapTransaction,
  });

  final List<TransactionItem> transactions;
  final VoidCallback onSeeAll;
  final ValueChanged<TransactionItem> onTapTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Riwayat Transaksi Terakhir',
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text('Lihat Semua >'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SoftCard(
          child: transactions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Belum ada transaksi yang dicatat. Pergilah ke Arena dan catat tabunganmu!',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  children: List.generate(transactions.length, (index) {
                    final tx = transactions[index];
                    final isSaving = tx.type == TransactionType.saving;
                    return Column(
                      children: [
                        InkWell(
                          onTap: () => onTapTransaction(tx),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: isSaving
                                      ? scheme.primaryContainer
                                      : scheme.errorContainer,
                                  child: Icon(
                                    isSaving
                                        ? Icons.arrow_upward
                                        : (tx.category?.icon ??
                                            Icons.arrow_downward),
                                    size: 16,
                                    color: isSaving
                                        ? scheme.onPrimaryContainer
                                        : scheme.onErrorContainer,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.description,
                                        style: theme.textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        formatDate(tx.date),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${isSaving ? "+" : "-"}${formatRupiah(tx.amount)}',
                                  style: tabularStyle(
                                    theme.textTheme.labelLarge?.copyWith(
                                      color: isSaving
                                          ? game.heroHpText
                                          : game.monsterHpText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (index < transactions.length - 1)
                          Divider(height: 8, color: game.outlineSubtle),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }
}

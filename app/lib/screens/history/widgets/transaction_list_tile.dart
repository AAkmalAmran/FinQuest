import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/transaction_item.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    required this.walletName,
    required this.onTap,
    required this.onDelete,
  });

  final TransactionItem transaction;
  final String walletName;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final isSaving = transaction.type == TransactionType.saving;
    final amountColor = isSaving ? game.heroHpText : game.monsterHpText;
    final sign = isSaving ? '+' : '-';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SoftCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor:
                  isSaving ? scheme.primaryContainer : scheme.errorContainer,
              child: Icon(
                isSaving
                    ? Icons.arrow_upward
                    : (transaction.category?.icon ?? Icons.arrow_downward),
                color: isSaving
                    ? scheme.onPrimaryContainer
                    : scheme.onErrorContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${isSaving ? "Tabungan" : (transaction.category?.label ?? "Pengeluaran")} • $walletName • ${formatDate(transaction.date)}',
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$sign${formatRupiah(transaction.amount)}',
              style: tabularStyle(
                theme.textTheme.labelLarge?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              tooltip: 'Hapus transaksi',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ],
        ),
      ),
    );
  }
}

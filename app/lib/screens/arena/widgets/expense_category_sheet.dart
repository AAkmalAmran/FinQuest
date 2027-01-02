import 'package:flutter/material.dart';

import '../../../models/budget.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';

/// Bottom sheet listing the 5 expense categories with today's remaining limit.
Future<ExpenseCategory?> showExpenseCategorySheet(
  BuildContext context,
  GameStore store,
  ExpenseCategory current,
) {
  return showModalBottomSheet<ExpenseCategory>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pilih Kategori Pengeluaran',
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ...ExpenseCategory.values.map((c) {
            final left = (store.budgetLimitFor(c) - store.spentTodayFor(c))
                .clamp(0, 999999999);
            return ListTile(
              leading: Icon(c.icon),
              title: Text(c.label),
              subtitle: Text('Sisa hari ini: ${formatRupiah(left)}'),
              trailing: c == current ? const Icon(Icons.check_circle) : null,
              onTap: () => Navigator.of(ctx).pop(c),
            );
          }),
        ],
      ),
    ),
  );
}

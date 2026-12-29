import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';

class TransactionModeToggle extends StatelessWidget {
  const TransactionModeToggle({
    required this.isSaving,
    required this.onChanged,
    super.key,
  });

  final bool isSaving;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final game = Theme.of(context).extension<GameColors>()!;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: game.surfaceInput, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          _buildSegment(context, 'Tabungan', Icons.shield_outlined, isSaving, () => onChanged(true)),
          _buildSegment(context, 'Pengeluaran', Icons.account_balance_wallet_outlined, !isSaving, () => onChanged(false)),
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    String label,
    IconData icon,
    bool active,
    VoidCallback onTap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final fg = active ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Expanded(
      child: Material(
        color: active ? scheme.primary : null,
        type: active ? MaterialType.canvas : MaterialType.transparency,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransactionPreviewBanner extends StatelessWidget {
  const TransactionPreviewBanner({
    required this.isSaving,
    required this.hpLost,
    required this.text,
    super.key,
  });

  final bool isSaving;
  final int hpLost;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final bg = isSaving
        ? game.buffBadgeFill
        : (hpLost > 0 ? scheme.errorContainer : game.surfaceInput);
    final fg = isSaving
        ? game.buffBadgeText
        : (hpLost > 0 ? scheme.onErrorContainer : scheme.onSurfaceVariant);
    final icon = isSaving
        ? Icons.auto_awesome
        : (hpLost > 0 ? Icons.warning_amber_rounded : Icons.account_balance_wallet_outlined);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: tabularStyle(theme.textTheme.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

Future<ExpenseCategory?> showExpenseCategorySheet(
  BuildContext context,
  GameStore store,
  ExpenseCategory current,
) {
  return showModalBottomSheet<ExpenseCategory>(
    context: context,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text('Pilih Kategori Pengeluaran', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...ExpenseCategory.values.map((c) {
            final left = (store.budgetLimitFor(c) - store.spentTodayFor(c)).clamp(0, 999999999);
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

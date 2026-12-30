import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/wallet.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';

Future<Wallet?> showWalletPickerSheet(
  BuildContext context, {
  required String selectedWalletId,
}) {
  return showModalBottomSheet<Wallet>(
    context: context,
    useSafeArea: true,
    builder: (ctx) {
      final wallets = ctx.read<GameStore>().wallets;
      final balances = ctx.read<GameStore>().walletBalances;
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;

      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Pilih Dompet / Rekening', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            ...wallets.map((wallet) {
              final palette = AppColors.walletPalette(wallet.color, theme.brightness);
              final balance = balances[wallet.id] ?? wallet.initialBalance;
              final isSelected = wallet.id == selectedWalletId;
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                leading: CircleAvatar(
                  backgroundColor: palette.fill,
                  foregroundColor: palette.foreground,
                  child: Icon(wallet.icon.icon, size: 20),
                ),
                title: Text(wallet.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  formatRupiah(balance),
                  style: tabularStyle(
                    theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle, color: scheme.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(wallet),
              );
            }),
          ],
        ),
      );
    },
  );
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/wallet.dart';
import '../../../utils/formatters.dart';

/// Tappable row showing the active wallet and its balance.
class WalletSelectorRow extends StatelessWidget {
  const WalletSelectorRow({
    required this.wallet,
    required this.balance,
    required this.onTap,
    super.key,
  });

  final Wallet wallet;
  final int balance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final palette = AppColors.walletPalette(wallet.color, theme.brightness);

    return Material(
      color: game.surfaceInput,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: palette.fill,
                foregroundColor: palette.foreground,
                child: Icon(wallet.icon.icon, size: 15),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  wallet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(balance),
                style: tabularStyle(
                  theme.textTheme.bodySmall?.copyWith(
                    color: balance < 0
                        ? game.monsterHpText
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.expand_more, size: 18, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/wallet.dart';
import '../../../utils/formatters.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({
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
    final palette = AppColors.walletPalette(wallet.color, theme.brightness);
    final fg = palette.foreground;

    return Semantics(
      button: true,
      label:
          '${wallet.name}, saldo ${formatRupiah(balance)}${wallet.includeInTotal ? '' : ', di luar saldo utama'}',
      child: Material(
        color: palette.fill,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.fill, palette.fillEnd],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -12,
                  bottom: -14,
                  child: Icon(
                    wallet.icon.icon,
                    size: 76,
                    color: fg.withValues(alpha: 0.16),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: fg.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(wallet.icon.icon, size: 18, color: fg),
                          ),
                          const Spacer(),
                          if (!wallet.includeInTotal)
                            Tooltip(
                              message: 'Di luar Saldo Utama',
                              child: Icon(
                                Icons.visibility_off_outlined,
                                size: 16,
                                color: fg.withValues(alpha: 0.9),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        wallet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatRupiah(balance),
                          style: tabularStyle(
                            theme.textTheme.titleMedium?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

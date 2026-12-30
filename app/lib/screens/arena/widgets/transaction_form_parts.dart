import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../models/wallet.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final game = Theme.of(context).extension<GameColors>()!;
    final dur = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220);

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: game.surfaceInput, borderRadius: BorderRadius.circular(999)),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isSaving ? Alignment.centerLeft : Alignment.centerRight,
            duration: dur,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(999)),
              ),
            ),
          ),
          Row(
            children: [
              _buildSegment(context, 'Tabungan', Icons.shield_outlined, isSaving, dur, () => onChanged(true)),
              _buildSegment(context, 'Pengeluaran', Icons.account_balance_wallet_outlined, !isSaving, dur, () => onChanged(false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(BuildContext context, String label, IconData icon, bool active, Duration dur, VoidCallback onTap) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: active ? scheme.onPrimary : scheme.onSurfaceVariant),
              duration: dur,
              builder: (context, fg, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 4),
                  Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg))),
                ],
              ),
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
    this.isWarning = false,
    super.key,
  });

  final bool isSaving;
  final int hpLost;
  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final showAlert = !isSaving && (hpLost > 0 || isWarning);
    final bg = isSaving ? game.buffBadgeFill : (showAlert ? scheme.errorContainer : game.surfaceInput);
    final fg = isSaving ? game.buffBadgeText : (showAlert ? scheme.onErrorContainer : scheme.onSurfaceVariant);
    final icon = isSaving ? Icons.auto_awesome : (showAlert ? Icons.warning_amber_rounded : Icons.account_balance_wallet_outlined);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: tabularStyle(theme.textTheme.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w600))),
          ),
        ],
      ),
    );
  }
}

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
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(balance),
                style: tabularStyle(
                  theme.textTheme.bodySmall?.copyWith(
                    color: balance < 0 ? game.monsterHpText : scheme.onSurfaceVariant,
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

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../utils/formatters.dart';

/// Live preview under the form: attack damage (saving) or budget / penalty
/// warning (expense), always icon + text.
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
    final bg = isSaving
        ? game.buffBadgeFill
        : (showAlert ? scheme.errorContainer : game.surfaceInput);
    final fg = isSaving
        ? game.buffBadgeText
        : (showAlert ? scheme.onErrorContainer : scheme.onSurfaceVariant);
    final icon = isSaving
        ? Icons.auto_awesome
        : (showAlert
              ? Icons.warning_amber_rounded
              : Icons.account_balance_wallet_outlined);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: tabularStyle(
                theme.textTheme.bodySmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds the Indonesian preview text shown in [TransactionPreviewBanner].
String buildTransactionPreviewText({
  required bool isSaving,
  required int amount,
  required int baseDamage,
  required int totalDamage,
  required int attackBuff,
  required int equipmentBonusAtk,
  required int hpLost,
  required bool willGoNegative,
  required String walletName,
  required int balanceAfter,
  required String categoryLabel,
  required int spentToday,
  required int limit,
}) {
  if (isSaving) {
    if (amount <= 0) {
      return 'Tabungan menyerang Monster'
          '${attackBuff > 0 ? " (+$attackBuff Buff aktif)" : ""}.';
    }
    return 'Serangan: $baseDamage DMG'
        '${attackBuff > 0 ? " + $attackBuff Buff" : ""}'
        '${equipmentBonusAtk > 0 ? " + $equipmentBonusAtk Equip" : ""}'
        ' = $totalDamage DMG!';
  }
  // Non-breaking spaces keep "Rp 35.000" on one line when the text wraps.
  String rp(int v) => formatRupiah(v).replaceAll(' ', '\u00A0');
  final minus = 'Saldo $walletName akan minus ${rp(-balanceAfter)}.';
  if (hpLost > 0 && willGoNegative) {
    return 'Melewati batas! Prediksi penalti: -$hpLost HP Hero • $minus';
  }
  if (hpLost > 0) return 'Melewati batas! Prediksi penalti: -$hpLost HP Hero';
  if (willGoNegative) return minus;
  return 'Aman! Belum melewati batas $categoryLabel hari ini.';
}

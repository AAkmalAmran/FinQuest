import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import 'transaction_preview_banner.dart';

/// Reads battle stats from [GameStore] and shows what will happen before the
/// user submits: attack damage (saving) or penalty / wallet warning (expense).
class TransactionPreviewSection extends StatelessWidget {
  const TransactionPreviewSection({
    super.key,
    required this.isSaving,
    required this.amount,
    required this.category,
    required this.walletName,
    required this.balance,
  });

  final bool isSaving;
  final int amount;
  final ExpenseCategory category;
  final String walletName;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final limit = context.select<GameStore, int>(
      (s) => s.budgetLimitFor(category),
    );
    final spent = context.select<GameStore, int>(
      (s) => s.spentTodayFor(category),
    );
    final shield = context.select<GameStore, int>(
      (s) => s.gameState.shieldPercent,
    );
    final buff = context.select<GameStore, int>((s) => s.gameState.attackBuff);
    final equip = context.select<GameStore, int>(
      (s) => s.gameState.equipmentBonusAtk,
    );
    final done = context.select<GameStore, bool>(
      (s) => s.gameState.isAdventureComplete,
    );

    final overage = GameRules.newOverage(
      limit: limit,
      spentBefore: spent,
      amount: amount,
    );
    final hpLost = GameRules.calculateShieldedHpLost(
      rawHpLost: GameRules.calculateOverageHpLost(overage),
      shieldPercent: shield,
    );
    final willGoNegative = !isSaving && amount > balance;

    return TransactionPreviewBanner(
      isSaving: isSaving,
      hpLost: hpLost,
      isWarning: willGoNegative,
      text: buildTransactionPreviewText(
        isSaving: isSaving,
        amount: amount,
        baseDamage: GameRules.calculateSavingBaseDamage(amount),
        totalDamage: GameRules.calculateSavingDamage(
          amount: amount,
          attackBuff: buff,
          isAdventureComplete: done,
          equipmentBonusAtk: equip,
        ),
        attackBuff: buff,
        equipmentBonusAtk: equip,
        hpLost: hpLost,
        willGoNegative: willGoNegative,
        walletName: walletName,
        balanceAfter: balance - amount,
        categoryLabel: category.label,
        spentToday: spent,
        limit: limit,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../providers/game_store.dart';
import 'daily_budget_meter.dart';
import 'expense_category_chips.dart';

/// Expense-only part of the Arena form: category chips plus today's limit
/// meter for the selected category (including the amount being typed).
class ExpenseDetailsSection extends StatelessWidget {
  const ExpenseDetailsSection({
    super.key,
    required this.category,
    required this.pendingAmount,
    required this.onCategoryChanged,
  });

  final ExpenseCategory category;
  final int pendingAmount;
  final ValueChanged<ExpenseCategory> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final limit = context.select<GameStore, int>(
      (s) => s.budgetLimitFor(category),
    );
    final spent = context.select<GameStore, int>(
      (s) => s.spentTodayFor(category),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseCategoryChips(selected: category, onSelected: onCategoryChanged),
        const SizedBox(height: 12),
        DailyBudgetMeter(
          category: category,
          spentToday: spent,
          limit: limit,
          pendingAmount: pendingAmount,
        ),
      ],
    );
  }
}

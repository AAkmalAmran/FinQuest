import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../models/game_results.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/soft_card.dart';
import 'expense_category_chips.dart';
import 'overage_preview_banner.dart';
import 'quick_amount_chips.dart';
import 'transaction_action_buttons.dart';
import 'transaction_input_fields.dart';

/// Inline Arena form: amount, note, expense category, live overage preview,
/// and the "Catat Tabungan" / "Catat Pengeluaran" actions (FR2, FR3).
class InlineTransactionForm extends StatefulWidget {
  const InlineTransactionForm({
    super.key,
    required this.onSavingCompleted,
    required this.onExpenseCompleted,
  });

  final ValueChanged<SavingResult> onSavingCompleted;
  final ValueChanged<ExpenseResult> onExpenseCompleted;

  @override
  State<InlineTransactionForm> createState() => _InlineTransactionFormState();
}

class _InlineTransactionFormState extends State<InlineTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _clearInputs() {
    _amountController.clear();
    _descController.clear();
  }

  Future<void> _submit({required bool isSaving}) async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final amount = int.parse(_amountController.text.trim());
    final desc = _descController.text.trim();
    final store = context.read<GameStore>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      if (isSaving) {
        final result = await store.recordSaving(
          amount: amount,
          description: desc,
        );
        _clearInputs();
        if (mounted) widget.onSavingCompleted(result);
      } else {
        final result = await store.recordExpense(
          amount: amount,
          category: _selectedCategory,
          description: desc,
        );
        _clearInputs();
        if (mounted) widget.onExpenseCompleted(result);
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan transaksi. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final category = _selectedCategory;
    final limit = context.select<GameStore, int>(
      (s) => s.budgetLimitFor(category),
    );
    final spentToday = context.select<GameStore, int>(
      (s) => s.spentTodayFor(category),
    );
    final shieldPercent = context.select<GameStore, int>(
      (s) => s.gameState.shieldPercent,
    );
    final predictedHpLost = GameRules.calculateShieldedHpLost(
      rawHpLost: GameRules.calculateOverageHpLost(
        GameRules.newOverage(
          limit: limit,
          spentBefore: spentToday,
          amount: int.tryParse(_amountController.text.trim()) ?? 0,
        ),
      ),
      shieldPercent: shieldPercent,
    );

    return SoftCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pencatatan Keuangan', style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              'Tabungan akan menyerang monster, pengeluaran akan melukaimu!',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TransactionInputFields(
              amountController: _amountController,
              descController: _descController,
            ),
            const SizedBox(height: 10),
            QuickAmountChips(
              selectedAmount: int.tryParse(_amountController.text.trim()),
              onSelected: (amount) =>
                  _amountController.value = TextEditingValue(
                    text: '$amount',
                    selection: TextSelection.collapsed(
                      offset: '$amount'.length,
                    ),
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Kategori Pengeluaran',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ExpenseCategoryChips(
              selected: category,
              onSelected: (value) => setState(() => _selectedCategory = value),
            ),
            const SizedBox(height: 10),
            OveragePreviewBanner(
              category: category,
              spentToday: spentToday,
              limit: limit,
              predictedHpLost: predictedHpLost,
            ),
            const SizedBox(height: 14),
            TransactionActionButtons(
              isSubmitting: _isSubmitting,
              onSaving: () => _submit(isSaving: true),
              onExpense: () => _submit(isSaving: false),
            ),
          ],
        ),
      ),
    );
  }
}

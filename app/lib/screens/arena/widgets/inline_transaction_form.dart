import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../models/game_results.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import '../../../utils/validators.dart';
import '../../../widgets/soft_card.dart';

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

  Future<void> _submit({required bool isSaving}) async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final amount = int.parse(_amountController.text.trim());
    final desc = _descController.text.trim();
    final store = context.read<GameStore>();

    try {
      if (isSaving) {
        final result = await store.recordSaving(
          amount: amount,
          description: desc,
        );
        _amountController.clear();
        _descController.clear();
        if (mounted) widget.onSavingCompleted(result);
      } else {
        final result = await store.recordExpense(
          amount: amount,
          category: _selectedCategory,
          description: desc,
        );
        _amountController.clear();
        _descController.clear();
        if (mounted) widget.onExpenseCompleted(result);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    final limit = context.select<GameStore, int>(
      (s) => s.budgetLimitFor(_selectedCategory),
    );
    final spentToday = context.select<GameStore, int>(
      (s) => s.spentTodayFor(_selectedCategory),
    );
    final shieldPercent = context.select<GameStore, int>(
      (s) => s.gameState.shieldPercent,
    );

    final typedAmount = int.tryParse(_amountController.text.trim()) ?? 0;
    final predictedOverage = GameRules.newOverage(
      limit: limit,
      spentBefore: spentToday,
      amount: typedAmount,
    );
    final rawPredictedHpLost = GameRules.calculateOverageHpLost(predictedOverage);
    final predictedHpLost = GameRules.calculateShieldedHpLost(
      rawHpLost: rawPredictedHpLost,
      shieldPercent: shieldPercent,
    );

    return SoftCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pencatatan Keuangan',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 2),
            Text(
              'Tabungan akan menyerang monster, pengeluaran akan melukaimu!',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: 'Nominal Uang (Rp)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: Validators.validateAmount,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descController,
              maxLength: GameRules.maxDescriptionLength,
              decoration: const InputDecoration(
                hintText: 'Catatan / Alasan',
                prefixIcon: Icon(Icons.edit_note_outlined),
                counterText: '',
              ),
              validator: Validators.validateDescription,
            ),
            const SizedBox(height: 12),
            Text(
              'Kategori Pengeluaran',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values.map((category) {
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  avatar: Icon(
                    category.icon,
                    size: 16,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(category.label),
                  selected: selected,
                  selectedColor: scheme.primaryContainer,
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: predictedHpLost > 0
                    ? scheme.errorContainer
                    : game.surfaceInput,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    predictedHpLost > 0
                        ? Icons.warning_amber_rounded
                        : Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: predictedHpLost > 0
                        ? scheme.onErrorContainer
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      predictedHpLost > 0
                          ? 'Melebihi batas! Jika dicatat sebagai pengeluaran, Hero kehilangan $predictedHpLost HP.'
                          : 'Batas ${_selectedCategory.label} hari ini: ${formatRupiah(spentToday)} / ${formatRupiah(limit)}',
                      style: tabularStyle(
                        theme.textTheme.bodySmall?.copyWith(
                          color: predictedHpLost > 0
                              ? scheme.onErrorContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        _isSubmitting ? null : () => _submit(isSaving: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: game.heroHpFill,
                      foregroundColor: scheme.onPrimary,
                    ),
                    icon: const Icon(Icons.savings_outlined, size: 18),
                    label: const Text('Catat Tabungan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _isSubmitting ? null : () => _submit(isSaving: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: game.monsterHpText,
                      side: BorderSide(color: game.monsterHpText, width: 1.5),
                    ),
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Catat Pengeluaran'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

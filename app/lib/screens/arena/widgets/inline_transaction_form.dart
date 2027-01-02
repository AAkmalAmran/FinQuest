import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../models/game_results.dart';
import '../../../models/wallet.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../utils/validators.dart';
import '../../../widgets/soft_card.dart';
import '../../wallet/widgets/wallet_picker_sheet.dart';
import 'daily_budget_meter.dart';
import 'nominal_input_box.dart';
import 'transaction_form_parts.dart';

/// Arena money form ("Catat Tabungan" / "Catat Pengeluaran"): mode toggle,
/// wallet, nominal with quick-add, daily budget meter (expense), note, live
/// preview, and submit with an Indonesian failure SnackBar.
class InlineTransactionForm extends StatefulWidget {
  const InlineTransactionForm({
    super.key,
    required this.onSavingCompleted,
    required this.onExpenseCompleted,
    this.amountFocusNode,
  });

  final ValueChanged<SavingResult> onSavingCompleted;
  final ValueChanged<ExpenseResult> onExpenseCompleted;
  final FocusNode? amountFocusNode;

  @override
  State<InlineTransactionForm> createState() => _InlineTransactionFormState();
}

class _InlineTransactionFormState extends State<InlineTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  bool _isSaving = true;
  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  String? _selectedWalletId;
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

  void _quickAdd(int delta) {
    final next = (parseRupiahDigits(_amountController.text) ?? 0) + delta;
    final text = formatRupiahDigits(next);
    _amountController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> _pickCategory(GameStore store) async {
    final picked = await showExpenseCategorySheet(
      context,
      store,
      _selectedCategory,
    );
    if (picked != null && mounted) setState(() => _selectedCategory = picked);
  }

  Future<void> _pickWallet(String currentId) async {
    final picked = await showWalletPickerSheet(
      context,
      selectedWalletId: currentId,
    );
    if (picked != null && mounted) {
      setState(() => _selectedWalletId = picked.id);
    }
  }

  Future<void> _submit(String walletId) async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    final amount = parseRupiahDigits(_amountController.text) ?? 0;
    final desc = _descController.text.trim();
    final store = context.read<GameStore>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_isSaving) {
        final result = await store.recordSaving(
          amount: amount,
          description: desc,
          walletId: walletId,
        );
        _clearInputs();
        if (mounted) widget.onSavingCompleted(result);
      } else {
        final result = await store.recordExpense(
          amount: amount,
          category: _selectedCategory,
          description: desc,
          walletId: walletId,
        );
        _clearInputs();
        if (mounted) widget.onExpenseCompleted(result);
      }
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan transaksi. Coba lagi.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _clearInputs() {
    _amountController.clear();
    _descController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<GameStore>();
    final wallets = context.select<GameStore, List<Wallet>>((s) => s.wallets);
    final balances = context.select<GameStore, Map<String, int>>(
      (s) => s.walletBalances,
    );
    final category = _selectedCategory;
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

    final wallet = wallets.firstWhere(
      (w) => w.id == _selectedWalletId,
      orElse: () => wallets.isNotEmpty ? wallets.first : Wallet.defaultWallet(),
    );
    final balance = balances[wallet.id] ?? wallet.initialBalance;
    final amount = parseRupiahDigits(_amountController.text) ?? 0;
    final overage = GameRules.newOverage(
      limit: limit,
      spentBefore: spent,
      amount: amount,
    );
    final hpLost = GameRules.calculateShieldedHpLost(
      rawHpLost: GameRules.calculateOverageHpLost(overage),
      shieldPercent: shield,
    );
    final willGoNegative = !_isSaving && amount > balance;
    final previewText = buildTransactionPreviewText(
      isSaving: _isSaving,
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
      walletName: wallet.name,
      balanceAfter: balance - amount,
      categoryLabel: category.label,
      spentToday: spent,
      limit: limit,
    );

    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TransactionModeToggle(
              isSaving: _isSaving,
              onChanged: (v) => setState(() => _isSaving = v),
            ),
            const SizedBox(height: 12),
            WalletSelectorRow(
              wallet: wallet,
              balance: balance,
              onTap: () => _pickWallet(wallet.id),
            ),
            const SizedBox(height: 12),
            NominalInputBox(
              isSaving: _isSaving,
              controller: _amountController,
              focusNode: widget.amountFocusNode,
              selectedCategory: category,
              budgetLimit: limit,
              spentToday: spent,
              onQuickAdd: _quickAdd,
              onPickCategory: () => _pickCategory(store),
            ),
            if (!_isSaving) ...[
              const SizedBox(height: 12),
              DailyBudgetMeter(
                category: category,
                spentToday: spent,
                limit: limit,
                pendingAmount: amount,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _descController,
              maxLength: GameRules.maxDescriptionLength,
              decoration: const InputDecoration(
                hintText: 'Catatan singkat (opsional)',
                prefixIcon: Icon(Icons.edit_note_outlined),
                counterText: '',
              ),
              validator: Validators.validateDescription,
            ),
            const SizedBox(height: 10),
            TransactionPreviewBanner(
              isSaving: _isSaving,
              hpLost: hpLost,
              isWarning: willGoNegative,
              text: previewText,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : () => _submit(wallet.id),
              style: FilledButton.styleFrom(
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(52),
              ),
              icon: _isSubmitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_isSaving ? Icons.bolt : Icons.receipt_long_outlined),
              label: Text(
                _isSaving
                    ? 'Serang Monster (Catat Tabungan)'
                    : 'Catat Pengeluaran',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../models/game_results.dart';
import '../../../models/wallet.dart';
import '../../../providers/game_rules.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../utils/validators.dart';
import '../../../widgets/soft_card.dart';
import '../../wallet/widgets/wallet_picker_sheet.dart';
import 'nominal_input_box.dart';
import 'transaction_form_parts.dart';

class InlineTransactionForm extends StatefulWidget {
  const InlineTransactionForm({super.key, required this.onSavingCompleted, required this.onExpenseCompleted, this.amountFocusNode});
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
    _amountController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _quickAdd(int delta) {
    final next = (parseRupiahDigits(_amountController.text) ?? 0) + delta;
    final formatted = formatRupiahDigits(next);
    _amountController.value = TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }

  Future<void> _pickCategory(GameStore store) async {
    final picked = await showExpenseCategorySheet(context, store, _selectedCategory);
    if (picked != null && mounted) setState(() => _selectedCategory = picked);
  }

  Future<void> _pickWallet(String currentWalletId) async {
    final picked = await showWalletPickerSheet(context, selectedWalletId: currentWalletId);
    if (picked != null && mounted) setState(() => _selectedWalletId = picked.id);
  }

  Future<void> _submit(String walletId) async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    final amount = parseRupiahDigits(_amountController.text) ?? 0;
    final desc = _descController.text.trim();
    final store = context.read<GameStore>();
    try {
      if (_isSaving) {
        final result = await store.recordSaving(amount: amount, description: desc, walletId: walletId);
        _amountController.clear();
        _descController.clear();
        if (mounted) widget.onSavingCompleted(result);
      } else {
        final result = await store.recordExpense(amount: amount, category: _selectedCategory, description: desc, walletId: walletId);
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
    final store = context.read<GameStore>();
    final wallets = context.select<GameStore, List<Wallet>>((s) => s.wallets);
    final walletBalances = context.select<GameStore, Map<String, int>>((s) => s.walletBalances);
    final limit = context.select<GameStore, int>((s) => s.budgetLimitFor(_selectedCategory));
    final spent = context.select<GameStore, int>((s) => s.spentTodayFor(_selectedCategory));
    final shield = context.select<GameStore, int>((s) => s.gameState.shieldPercent);
    final buff = context.select<GameStore, int>((s) => s.gameState.attackBuff);
    final equip = context.select<GameStore, int>((s) => s.gameState.equipmentBonusAtk);
    final done = context.select<GameStore, bool>((s) => s.gameState.isAdventureComplete);

    final activeWallet = wallets.firstWhere(
      (w) => w.id == _selectedWalletId,
      orElse: () => wallets.isNotEmpty ? wallets.first : Wallet.defaultWallet(),
    );
    final activeBalance = walletBalances[activeWallet.id] ?? activeWallet.initialBalance;

    final amount = parseRupiahDigits(_amountController.text) ?? 0;
    final baseDmg = GameRules.calculateSavingBaseDamage(amount);
    final totalDmg = GameRules.calculateSavingDamage(amount: amount, attackBuff: buff, isAdventureComplete: done, equipmentBonusAtk: equip);
    final overage = GameRules.newOverage(limit: limit, spentBefore: spent, amount: amount);
    final hpLost = GameRules.calculateShieldedHpLost(rawHpLost: GameRules.calculateOverageHpLost(overage), shieldPercent: shield);
    final willGoNegative = !_isSaving && amount > activeBalance;

    String bannerText;
    if (_isSaving) {
      bannerText = amount > 0
          ? 'Serangan: $baseDmg DMG${buff > 0 ? " + $buff Buff" : ""}${equip > 0 ? " + $equip Equip" : ""} = $totalDmg DMG!'
          : 'Tabungan menyerang Monster${buff > 0 ? " (+$buff Buff aktif)" : ""}.';
    } else if (hpLost > 0 && willGoNegative) {
      bannerText = 'Melewati batas! Prediksi penalti: -$hpLost HP Hero • Saldo ${activeWallet.name} akan minus (${formatRupiah(activeBalance - amount)}).';
    } else if (hpLost > 0) {
      bannerText = 'Melewati batas! Prediksi penalti: -$hpLost HP Hero';
    } else if (willGoNegative) {
      bannerText = 'Saldo ${activeWallet.name} akan minus (${formatRupiah(activeBalance - amount)}).';
    } else {
      bannerText = 'Batas ${_selectedCategory.label}: ${formatRupiah(spent)} / ${formatRupiah(limit)}';
    }

    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TransactionModeToggle(isSaving: _isSaving, onChanged: (v) => setState(() => _isSaving = v)),
            const SizedBox(height: 12),
            WalletSelectorRow(
              wallet: activeWallet,
              balance: activeBalance,
              onTap: () => _pickWallet(activeWallet.id),
            ),
            const SizedBox(height: 12),
            NominalInputBox(
              isSaving: _isSaving,
              controller: _amountController,
              focusNode: widget.amountFocusNode,
              selectedCategory: _selectedCategory,
              budgetLimit: limit,
              spentToday: spent,
              onQuickAdd: _quickAdd,
              onPickCategory: () => _pickCategory(store),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descController,
              maxLength: GameRules.maxDescriptionLength,
              decoration: const InputDecoration(hintText: 'Catatan singkat (opsional)', prefixIcon: Icon(Icons.edit_note_outlined), counterText: ''),
              validator: Validators.validateDescription,
            ),
            const SizedBox(height: 10),
            TransactionPreviewBanner(isSaving: _isSaving, hpLost: hpLost, isWarning: willGoNegative, text: bannerText),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : () => _submit(activeWallet.id),
              style: FilledButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size.fromHeight(52)),
              icon: Icon(_isSaving ? Icons.bolt : Icons.receipt_long_outlined),
              label: Text(_isSaving ? 'Serang Monster (Catat Tabungan)' : 'Catat Pengeluaran'),
            ),
          ],
        ),
      ),
    );
  }
}

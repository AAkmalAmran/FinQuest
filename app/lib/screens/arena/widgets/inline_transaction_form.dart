import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../models/game_results.dart';
import '../../../models/wallet.dart';
import '../../../providers/game_store.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../widgets/soft_card.dart';
import '../../wallet/widgets/wallet_picker_sheet.dart';
import 'expense_details_section.dart';
import 'nominal_input_box.dart';
import 'transaction_note_field.dart';
import 'transaction_mode_toggle.dart';
import 'transaction_preview_section.dart';
import 'transaction_submit_button.dart';
import 'wallet_selector_row.dart';

/// Arena money form. Flow, top to bottom: mode -> how much -> for what
/// (expense) + today's limit -> wallet -> note -> preview -> submit.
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
  ExpenseCategory _category = ExpenseCategory.food;
  String? _walletId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_rebuild);
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickWallet(String currentId) async {
    final picked = await showWalletPickerSheet(
      context,
      selectedWalletId: currentId,
    );
    if (picked != null && mounted) setState(() => _walletId = picked.id);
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
          category: _category,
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
    final wallets = context.select<GameStore, List<Wallet>>((s) => s.wallets);
    final balances = context.select<GameStore, Map<String, int>>(
      (s) => s.walletBalances,
    );
    final wallet = wallets.firstWhere(
      (w) => w.id == _walletId,
      orElse: () => wallets.isNotEmpty ? wallets.first : Wallet.defaultWallet(),
    );
    final balance = balances[wallet.id] ?? wallet.initialBalance;
    final amount = parseRupiahDigits(_amountController.text) ?? 0;
    const gap = SizedBox(height: 12);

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
            gap,
            NominalInputBox(
              isSaving: _isSaving,
              controller: _amountController,
              focusNode: widget.amountFocusNode,
            ),
            if (!_isSaving) ...[
              gap,
              ExpenseDetailsSection(
                category: _category,
                pendingAmount: amount,
                onCategoryChanged: (c) => setState(() => _category = c),
              ),
            ],
            gap,
            WalletSelectorRow(
              wallet: wallet,
              balance: balance,
              onTap: () => _pickWallet(wallet.id),
            ),
            gap,
            TransactionNoteField(controller: _descController),
            const SizedBox(height: 10),
            TransactionPreviewSection(
              isSaving: _isSaving,
              amount: amount,
              category: _category,
              walletName: wallet.name,
              balance: balance,
            ),
            const SizedBox(height: 14),
            TransactionSubmitButton(
              isSaving: _isSaving,
              isSubmitting: _isSubmitting,
              onPressed: () => _submit(wallet.id),
            ),
          ],
        ),
      ),
    );
  }
}

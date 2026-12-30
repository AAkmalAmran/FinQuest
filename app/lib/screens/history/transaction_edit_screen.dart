import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/budget.dart';
import '../../models/transaction_item.dart';
import '../../models/wallet.dart';
import '../../providers/game_rules.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/responsive_body.dart';
import '../arena/widgets/transaction_form_parts.dart';
import '../wallet/widgets/wallet_picker_sheet.dart';

class TransactionEditScreen extends StatefulWidget {
  const TransactionEditScreen({
    super.key,
    required this.transaction,
  });

  final TransactionItem transaction;

  @override
  State<TransactionEditScreen> createState() => _TransactionEditScreenState();
}

class _TransactionEditScreenState extends State<TransactionEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descController;
  ExpenseCategory? _category;
  late String _walletId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.transaction.amount.toString(),
    );
    _descController = TextEditingController(
      text: widget.transaction.description,
    );
    _category = widget.transaction.category;
    _walletId = widget.transaction.walletId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final amount = int.parse(_amountController.text.trim());
    final rawDesc = _descController.text.trim();
    final isExpense = widget.transaction.type == TransactionType.expense;
    final desc = rawDesc.isEmpty
        ? (isExpense ? (_category?.label ?? 'Pengeluaran') : 'Tabungan')
        : rawDesc;

    final updated = widget.transaction.copyWith(
      amount: amount,
      description: desc,
      category: isExpense ? (_category ?? ExpenseCategory.other) : null,
      walletId: _walletId,
    );

    await context.read<GameStore>().updateTransaction(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan transaksi disimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isExpense = widget.transaction.type == TransactionType.expense;
    final wallet = context.select<GameStore, Wallet>((s) => s.walletById(_walletId));
    final walletBalance = context.select<GameStore, int>((s) => s.balanceForWallet(wallet.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubah Transaksi'),
      ),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mengubah transaksi tidak akan menghitung ulang efek pertempuran (HP/XP/Emas) yang sudah terjadi.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: widget.transaction.type.label,
                  readOnly: true,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Tipe Transaksi (Tetap)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: formatDate(widget.transaction.date),
                  readOnly: true,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal & Waktu (Tetap)',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Dompet / Rekening',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                WalletSelectorRow(
                  wallet: wallet,
                  balance: walletBalance,
                  onTap: () async {
                    final picked = await showWalletPickerSheet(
                      context,
                      selectedWalletId: wallet.id,
                    );
                    if (picked != null && mounted) {
                      setState(() => _walletId = picked.id);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
                    prefixText: 'Rp ',
                  ),
                  validator: Validators.validateAmount,
                ),
                if (isExpense) ...[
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
                      final selected =
                          (_category ?? ExpenseCategory.other) == category;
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
                          setState(() => _category = category);
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLength: GameRules.maxDescriptionLength,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                  ),
                  validator: Validators.validateDescription,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Simpan Perubahan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

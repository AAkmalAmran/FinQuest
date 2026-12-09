import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/budget.dart';
import '../../models/transaction_item.dart';
import '../../providers/game_rules.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/responsive_body.dart';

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
      category: isExpense ? _category : null,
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
                          'Tipe (${widget.transaction.type.label}) & tanggal (${formatDate(widget.transaction.date)}) bersifat tetap. Mengubah transaksi memperbarui anggaran & total tanpa menghitung ulang efek pertarungan lama.',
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
                  DropdownButtonFormField<ExpenseCategory>(
                    initialValue: _category ?? ExpenseCategory.other,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Pengeluaran',
                    ),
                    items: ExpenseCategory.values
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLength: GameRules.maxDescriptionLength,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                  ),
                  validator: Validators.validateDescription,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan Perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

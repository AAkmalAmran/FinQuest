import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../providers/game_store.dart';
import '../../../utils/validators.dart';

class BudgetSettingsSheet extends StatefulWidget {
  const BudgetSettingsSheet({
    super.key,
    required this.budgets,
  });

  final List<Budget> budgets;

  @override
  State<BudgetSettingsSheet> createState() => _BudgetSettingsSheetState();
}

class _BudgetSettingsSheetState extends State<BudgetSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final Map<ExpenseCategory, TextEditingController> _controllers;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final category in ExpenseCategory.values)
        category: TextEditingController(
          text: widget.budgets
              .firstWhere(
                (b) => b.category == category,
                orElse: () => Budget(
                  category: category,
                  dailyLimit: category.defaultLimit,
                ),
              )
              .dailyLimit
              .toString(),
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final updated = ExpenseCategory.values
        .map(
          (cat) => Budget(
            category: cat,
            dailyLimit: int.parse(_controllers[cat]!.text.trim()),
          ),
        )
        .toList();

    await context.read<GameStore>().updateBudgets(updated);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Atur Batas Anggaran Harian',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Tutup',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Minimal batas setiap kategori adalah Rp 1.000.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              ...ExpenseCategory.values.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[category],
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: category.label,
                      prefixIcon: Icon(category.icon),
                      prefixText: 'Rp ',
                    ),
                    validator: Validators.validateBudgetLimit,
                  ),
                );
              }),
              const SizedBox(height: 4),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Simpan Batas Harian'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

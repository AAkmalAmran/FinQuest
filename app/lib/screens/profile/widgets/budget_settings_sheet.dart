import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../models/budget.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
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
  String? _saveError;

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
    setState(() => _saveError = null);
    if (!_formKey.currentState!.validate()) return;

    final updated = <Budget>[];
    for (final cat in ExpenseCategory.values) {
      final parsed = int.tryParse(_controllers[cat]!.text.trim());
      if (parsed == null || parsed < 1000) {
        setState(() {
          _saveError = 'Periksa kembali nominal batas ${cat.label}.';
        });
        return;
      }
      updated.add(Budget(category: cat, dailyLimit: parsed));
    }

    setState(() => _isSaving = true);
    try {
      await context.read<GameStore>().updateBudgets(updated);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saveError = 'Gagal menyimpan batas anggaran. Coba lagi.';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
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
                  ...ExpenseCategory.values.map(
                    (category) => _BudgetCategoryField(
                      category: category,
                      controller: _controllers[category]!,
                      enabled: !_isSaving,
                    ),
                  ),
                  if (_saveError != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _saveError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving ? 'Menyimpan...' : 'Simpan Batas Harian',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BudgetCategoryField extends StatelessWidget {
  const _BudgetCategoryField({
    required this.category,
    required this.controller,
    required this.enabled,
  });

  final ExpenseCategory category;
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final parsed = int.tryParse(value.text.trim());
          final helper = parsed != null && parsed >= 1000
              ? 'Batas harian: ${formatRupiah(parsed)}'
              : 'Contoh: ${formatRupiah(category.defaultLimit)}';
          return TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            style: tabularStyle(null),
            decoration: InputDecoration(
              labelText: category.label,
              prefixIcon: Icon(category.icon),
              prefixText: 'Rp ',
              helperText: helper,
              helperStyle: tabularStyle(Theme.of(context).textTheme.bodySmall),
            ),
            validator: Validators.validateBudgetLimit,
          );
        },
      ),
    );
  }
}

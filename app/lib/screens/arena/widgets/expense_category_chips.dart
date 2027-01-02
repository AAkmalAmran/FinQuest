import 'package:flutter/material.dart';

import '../../../models/budget.dart';

/// One-tap expense category picker: wrapped icon + label chips, so every
/// option is visible without scrolling or opening a sheet.
class ExpenseCategoryChips extends StatelessWidget {
  const ExpenseCategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Untuk apa?', style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final c in ExpenseCategory.values)
              ChoiceChip(
                selected: c == selected,
                showCheckmark: false,
                avatar: Icon(
                  c.icon,
                  size: 18,
                  color: c == selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(c.label),
                selectedColor: scheme.primaryContainer,
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  color: c == selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                  fontWeight: c == selected ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (_) => onSelected(c),
              ),
          ],
        ),
      ],
    );
  }
}

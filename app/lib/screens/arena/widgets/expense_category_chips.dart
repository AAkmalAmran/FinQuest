import 'package:flutter/material.dart';

import '../../../models/budget.dart';

/// Single-select chips for the 5 expense categories
/// (`food`, `transport`, `entertainment`, `shopping`, `other`).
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

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in ExpenseCategory.values)
          ChoiceChip(
            avatar: Icon(
              category.icon,
              size: 16,
              color: category == selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
            label: Text(category.label),
            selected: category == selected,
            selectedColor: scheme.primaryContainer,
            labelStyle: theme.textTheme.labelMedium?.copyWith(
              color: category == selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurface,
            ),
            onSelected: (_) => onSelected(category),
          ),
      ],
    );
  }
}

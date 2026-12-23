import 'package:flutter/material.dart';

import '../../../utils/formatters.dart';

/// One-tap preset amounts that fill the "Nominal Uang (Rp)" field.
class QuickAmountChips extends StatelessWidget {
  const QuickAmountChips({
    super.key,
    required this.selectedAmount,
    required this.onSelected,
  });

  static const List<int> presets = [5000, 10000, 25000, 50000];

  final int? selectedAmount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final amount in presets) ...[
            ChoiceChip(
              label: Text(formatRupiah(amount)),
              selected: selectedAmount == amount,
              selectedColor: scheme.primaryContainer,
              labelStyle: tabularStyle(
                theme.textTheme.labelMedium?.copyWith(
                  color: selectedAmount == amount
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
              onSelected: (_) => onSelected(amount),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

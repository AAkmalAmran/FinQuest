import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/budget.dart';
import '../../../utils/formatters.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../utils/validators.dart';

class NominalInputBox extends StatelessWidget {
  const NominalInputBox({
    required this.isSaving,
    required this.controller,
    required this.focusNode,
    required this.selectedCategory,
    required this.budgetLimit,
    required this.spentToday,
    required this.onQuickAdd,
    required this.onPickCategory,
    super.key,
  });

  final bool isSaving;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ExpenseCategory selectedCategory;
  final int budgetLimit;
  final int spentToday;
  final ValueChanged<int> onQuickAdd;
  final VoidCallback onPickCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final remaining = max(0, budgetLimit - spentToday);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: game.surfaceInput,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: game.outlineSubtle),
      ),
      child: Column(
        children: [
          Text(
            isSaving ? 'NILAI NOMINAL TABUNGAN' : 'NILAI NOMINAL PENGELUARAN',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: const [RupiahInputFormatter()],
            style: tabularStyle(
              theme.textTheme.headlineMedium?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              hintText: '0',
              prefixText: 'Rp ',
              prefixStyle: tabularStyle(
                theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 6,
                horizontal: 8,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
            ),
            validator: (value) =>
                Validators.validateAmount(stripRupiahDigits(value ?? '')),
          ),
          const SizedBox(height: 10),
          if (isSaving)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (final preset in const [
                  (10000, '+10rb'),
                  (25000, '+25rb'),
                  (50000, '+50rb'),
                ])
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: game.surfaceCard,
                    side: BorderSide(color: game.outlineSubtle),
                    label: Text(
                      preset.$2,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => onQuickAdd(preset.$1),
                  ),
              ],
            )
          else
            InkWell(
              onTap: onPickCategory,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: game.surfaceCard,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: game.outlineSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selectedCategory.icon,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${selectedCategory.label} • Sisa ${formatRupiah(remaining)}',
                        style: tabularStyle(
                          theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

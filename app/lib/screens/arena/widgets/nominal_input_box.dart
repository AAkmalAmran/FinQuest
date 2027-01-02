import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../../../utils/rupiah_input_formatter.dart';
import '../../../utils/validators.dart';

/// Big centered Rupiah field with a plain-language question and quick-add
/// chips (shown in both saving and expense mode).
class NominalInputBox extends StatelessWidget {
  const NominalInputBox({
    required this.isSaving,
    required this.controller,
    required this.focusNode,
    super.key,
  });

  final bool isSaving;
  final TextEditingController controller;
  final FocusNode? focusNode;

  static const List<(int, String)> presets = [
    (5000, '+5rb'),
    (10000, '+10rb'),
    (25000, '+25rb'),
    (50000, '+50rb'),
  ];

  void _quickAdd(int delta) {
    final next = (parseRupiahDigits(controller.text) ?? 0) + delta;
    final text = formatRupiahDigits(next);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final big = theme.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: game.surfaceInput,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: game.outlineSubtle),
      ),
      child: Column(
        children: [
          Text(
            isSaving
                ? 'Berapa yang kamu tabung?'
                : 'Berapa yang kamu belanjakan?',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: const [RupiahInputFormatter()],
            style: tabularStyle(
              big?.copyWith(fontSize: 28, color: scheme.onSurface),
            ),
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              hintText: '0',
              prefixText: 'Rp ',
              prefixStyle: tabularStyle(
                big?.copyWith(fontSize: 24, color: scheme.primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 8,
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
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (i, preset) in presets.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Tooltip(
                    message: 'Tambah ${formatRupiah(preset.$1)}',
                    child: OutlinedButton(
                      onPressed: () => _quickAdd(preset.$1),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        backgroundColor: game.surfaceCard,
                        foregroundColor: scheme.primary,
                        side: BorderSide(color: game.outlineSubtle),
                        shape: const StadiumBorder(),
                        textStyle: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: FittedBox(child: Text(preset.$2)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

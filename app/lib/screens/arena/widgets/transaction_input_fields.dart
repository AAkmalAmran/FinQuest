import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../providers/game_rules.dart';
import '../../../utils/validators.dart';

/// "Nominal Uang (Rp)" (digits only, > 0) and optional "Catatan / Alasan"
/// (<= 100 chars) fields used by the Arena form.
class TransactionInputFields extends StatelessWidget {
  const TransactionInputFields({
    super.key,
    required this.amountController,
    required this.descController,
  });

  final TextEditingController amountController;
  final TextEditingController descController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'Nominal Uang (Rp)',
            prefixIcon: Icon(Icons.payments_outlined),
          ),
          validator: Validators.validateAmount,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: descController,
          maxLength: GameRules.maxDescriptionLength,
          decoration: const InputDecoration(
            hintText: 'Catatan / Alasan',
            prefixIcon: Icon(Icons.edit_note_outlined),
            counterText: '',
          ),
          validator: Validators.validateDescription,
        ),
      ],
    );
  }
}

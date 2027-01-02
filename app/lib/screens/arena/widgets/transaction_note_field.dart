import 'package:flutter/material.dart';

import '../../../providers/game_rules.dart';
import '../../../utils/validators.dart';

/// Optional short note for an Arena transaction.
class TransactionNoteField extends StatelessWidget {
  const TransactionNoteField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLength: GameRules.maxDescriptionLength,
      decoration: const InputDecoration(
        hintText: 'Catatan singkat (opsional)',
        prefixIcon: Icon(Icons.edit_note_outlined),
        counterText: '',
      ),
      validator: Validators.validateDescription,
    );
  }
}

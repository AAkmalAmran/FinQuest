import 'package:flutter/material.dart';

import '../../../utils/validators.dart';

class EditHeroNameDialog extends StatefulWidget {
  const EditHeroNameDialog({super.key, required this.initialName});

  final String initialName;

  @override
  State<EditHeroNameDialog> createState() => _EditHeroNameDialogState();
}

class _EditHeroNameDialogState extends State<EditHeroNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama Pahlawan'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          decoration: const InputDecoration(labelText: 'Nama Pahlawan'),
          maxLength: 20,
          validator: Validators.validateDisplayName,
          autofocus: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

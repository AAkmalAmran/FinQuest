import 'package:flutter/material.dart';

/// Full-width pill submit button; shows a spinner while saving.
class TransactionSubmitButton extends StatelessWidget {
  const TransactionSubmitButton({
    super.key,
    required this.isSaving,
    required this.isSubmitting,
    required this.onPressed,
  });

  final bool isSaving;
  final bool isSubmitting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: isSubmitting ? null : onPressed,
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(52),
      ),
      icon: isSubmitting
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(isSaving ? Icons.bolt : Icons.receipt_long_outlined),
      label: Text(
        isSaving ? 'Serang Monster (Catat Tabungan)' : 'Catat Pengeluaran',
        textAlign: TextAlign.center,
      ),
    );
  }
}

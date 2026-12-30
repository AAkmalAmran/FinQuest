import 'package:flutter/services.dart';

String stripRupiahDigits(String raw) => raw.replaceAll(RegExp(r'[^\d]'), '');

int? parseRupiahDigits(String raw) {
  final digits = stripRupiahDigits(raw);
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

String formatRupiahDigits(int value) {
  if (value <= 0) return '';
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawDigits = stripRupiahDigits(newValue.text);
    if (rawDigits.isEmpty) {
      return const TextEditingValue();
    }
    final clamped =
        rawDigits.length > maxDigits ? rawDigits.substring(0, maxDigits) : rawDigits;
    final parsed = int.tryParse(clamped);
    if (parsed == null || parsed <= 0) {
      return const TextEditingValue();
    }
    final formatted = formatRupiahDigits(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

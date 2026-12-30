import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final NumberFormat _rupiahFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatRupiah(int amount) {
  if (amount < 0) {
    return '-${_rupiahFormatter.format(amount.abs())}';
  }
  return _rupiahFormatter.format(amount);
}

String formatDate(DateTime date) {
  return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
}

String formatShortDate(DateTime date) {
  return DateFormat('d MMM yyyy', 'id_ID').format(date);
}

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String todayKey() => dateKey(DateTime.now());

TextStyle? tabularStyle(TextStyle? style) {
  if (style == null) {
    return const TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
  }
  return style.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

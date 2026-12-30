import 'rupiah_input_formatter.dart';

class Validators {
  static String? validateAmount(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nominal wajib diisi.';
    }
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Masukkan angka bulat saja.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return 'Nominal harus lebih dari Rp 0.';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > 100) {
      return 'Catatan maksimal 100 karakter.';
    }
    return null;
  }

  static String? validateBudgetLimit(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Batas anggaran wajib diisi.';
    }
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Masukkan angka bulat saja.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1000) {
      return 'Minimal batas anggaran Rp 1.000.';
    }
    return null;
  }

  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 2 || trimmed.length > 20) {
      return 'Nama Pahlawan 2–20 karakter.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || !trimmed.contains('@') || !trimmed.contains('.')) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  static String? validateWalletName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama dompet wajib diisi.';
    }
    if (trimmed.length > 30) {
      return 'Nama dompet maksimal 30 karakter.';
    }
    return null;
  }

  static String? validateInitialBalance(String? value) {
    final digits = stripRupiahDigits(value ?? '');
    if (digits.isEmpty) {
      return null;
    }
    if (digits.length > 12) {
      return 'Saldo awal maksimal 12 digit.';
    }
    final parsed = int.tryParse(digits);
    if (parsed == null || parsed < 0) {
      return 'Saldo awal harus berupa angka bulat >= 0.';
    }
    return null;
  }
}

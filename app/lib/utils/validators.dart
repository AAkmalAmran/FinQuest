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
}

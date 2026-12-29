import 'package:flutter/material.dart';

class AuthValidators {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? heroName(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Nama pahlawan wajib diisi.';
    if (trimmed.length < 2 || trimmed.length > 20) {
      return 'Nama pahlawan harus 2 hingga 20 karakter.';
    }
    return null;
  }

  static String? email(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email wajib diisi.';
    if (trimmed.length > 255 || !_emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    return (value ?? '').isEmpty ? 'Kata sandi wajib diisi.' : null;
  }

  static String? registerPassword(String? value) {
    final String raw = value ?? '';
    if (raw.isEmpty) return 'Kata sandi wajib diisi.';
    if (raw.length < 8) return 'Kata sandi minimal 8 karakter.';
    if (raw.length > 72) return 'Kata sandi maksimal 72 karakter.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Konfirmasi kata sandi wajib diisi.';
    if (value != password) return 'Konfirmasi kata sandi tidak cocok.';
    return null;
  }
}

final RegExp _authErrorPrefixRegex = RegExp(
  r'^(ApiException\([^)]*\)|Exception|StateError):\s*',
);

String cleanAuthError(Object error, String fallback) {
  final String message = error.toString().replaceFirst(_authErrorPrefixRegex, '').trim();
  return message.isEmpty ? fallback : message;
}

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: text.bodySmall?.copyWith(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthPasswordDecoration {
  static InputDecoration build(
    String label, {
    required bool obscured,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: obscured ? 'Tampilkan $label' : 'Sembunyikan $label',
        onPressed: onToggle,
        icon: Icon(
          obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    );
  }
}

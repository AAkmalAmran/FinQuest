import 'package:flutter/material.dart';

class CloudSyncGuestSection extends StatelessWidget {
  const CloudSyncGuestSection({
    required this.onOpenLogin,
    required this.onOpenRegister,
    super.key,
  });

  final VoidCallback onOpenLogin;
  final VoidCallback onOpenRegister;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.cloud_outlined, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Akun & Cadangan Cloud', style: text.titleMedium),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Data tersimpan otomatis di perangkat ini. Masuk atau daftar untuk mencadangkan dan memulihkan progres antarperangkat.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: onOpenLogin,
          icon: const Icon(Icons.login),
          label: const Text('Masuk'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: onOpenRegister,
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('Daftar Akun'),
        ),
      ],
    );
  }
}

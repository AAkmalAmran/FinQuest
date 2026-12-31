import 'package:flutter/material.dart';

import '../../../widgets/soft_card.dart';

class ProfileReminderCard extends StatelessWidget {
  const ProfileReminderCard({
    super.key,
    required this.enabled,
    required this.isToggling,
    required this.onChanged,
  });

  final bool enabled;
  final bool isToggling;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          value: enabled,
          onChanged: isToggling ? null : onChanged,
          secondary: CircleAvatar(
            radius: 18,
            backgroundColor: scheme.primaryContainer,
            child: isToggling
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    enabled
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    size: 18,
                    color: scheme.onPrimaryContainer,
                  ),
          ),
          title: const Text('Pengingat Harian (20:00 WIB)'),
          subtitle: Text(
            enabled
                ? 'Aktif setiap hari sekitar pukul 20:00 WIB. Waktu dapat bergeser hingga sekitar 1 jam karena penghemat baterai Android.'
                : 'Aktifkan untuk pengingat catat tabungan & pengeluaran setiap malam.',
          ),
        ),
      ),
    );
  }
}

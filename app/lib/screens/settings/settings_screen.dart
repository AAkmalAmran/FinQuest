import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_session.dart';
import '../../providers/game_store.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';
import '../profile/widgets/cloud_sync_card.dart';
import '../profile/widgets/profile_reminder_card.dart';
import 'widgets/theme_settings_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isReminderDialogOpen = false;
  bool _isTogglingReminder = false;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleReminderToggle(bool value) async {
    if (_isTogglingReminder || _isReminderDialogOpen) return;
    if (value) {
      setState(() => _isReminderDialogOpen = true);
      final bool? proceed;
      try {
        proceed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Aktifkan Pengingat 20:00 WIB?'),
            content: const Text(
              'FinQuest akan meminta izin notifikasi untuk mengingatkanmu mencatat tabungan dan pengeluaran setiap hari sekitar pukul 20:00 WIB.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Nanti Saja'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Izinkan'),
              ),
            ],
          ),
        );
      } finally {
        if (mounted) setState(() => _isReminderDialogOpen = false);
      }
      if (proceed != true || !mounted) return;
    }

    setState(() => _isTogglingReminder = true);
    try {
      final success = await context.read<GameStore>().toggleReminder(value);
      if (value && !success) {
        _showSnack(
          'Izin notifikasi ditolak. Pengingat dimatikan; fitur lain tetap normal.',
        );
      } else {
        _showSnack(
          value
              ? 'Pengingat harian sekitar pukul 20:00 WIB aktif.'
              : 'Pengingat harian dimatikan.',
        );
      }
    } catch (_) {
      _showSnack('Gagal mengatur pengingat harian. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isTogglingReminder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<GameStore, bool>((s) => s.isLoading);
    final error = context.select<GameStore, String?>((s) => s.errorMessage);
    final themeMode = context.select<GameStore, ThemeMode>((s) => s.themeMode);
    final reminderEnabled = context.select<GameStore, bool>(
      (s) => s.gameState.reminderEnabled,
    );
    final session = context.select<GameStore, UserSession?>((s) => s.session);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(
        child: isLoading
            ? const AppLoadingView(message: 'Memuat pengaturan...')
            : error != null
                ? AppErrorView(
                    message: error,
                    onRetry: () => context.read<GameStore>().init(),
                  )
                : SingleChildScrollView(
                    child: ResponsiveBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ThemeSettingsCard(
                            currentMode: themeMode,
                            onChanged: (mode) =>
                                context.read<GameStore>().updateThemeMode(mode),
                          ),
                          const SizedBox(height: 14),
                          ProfileReminderCard(
                            enabled: reminderEnabled,
                            isToggling: _isTogglingReminder,
                            onChanged: _handleReminderToggle,
                          ),
                          const SizedBox(height: 14),
                          CloudSyncCard(
                            session: session,
                            onLogin: (email, password) =>
                                context.read<GameStore>().login(email, password),
                            onRegister: (name, email, password) =>
                                context.read<GameStore>().register(
                                      name,
                                      email,
                                      password,
                                    ),
                            onBackup: () =>
                                context.read<GameStore>().backupToCloud(),
                            onRestore: () =>
                                context.read<GameStore>().restoreFromCloud(),
                            onLogout: () => context.read<GameStore>().logout(),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/game_results.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import '../../../utils/validators.dart';
import '../../../widgets/soft_card.dart';

class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({super.key});

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  bool _isWorking = false;

  Future<void> _showAuthDialog({required bool isRegister}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isRegister ? 'Daftar Akun (Simulasi)' : 'Masuk (Simulasi)'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isRegister) ...[
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pahlawan',
                    ),
                    validator: Validators.validateDisplayName,
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Kata Sandi'),
                  validator: Validators.validatePassword,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(isRegister ? 'Daftar' : 'Masuk'),
          ),
        ],
      ),
    );

    if (submitted != true || !mounted) {
      nameCtrl.dispose();
      emailCtrl.dispose();
      passCtrl.dispose();
      return;
    }

    final store = context.read<GameStore>();
    setState(() => _isWorking = true);
    try {
      if (isRegister) {
        await store.registerMock(
          displayName: nameCtrl.text,
          email: emailCtrl.text,
          password: passCtrl.text,
        );
      } else {
        await store.loginMock(
          email: emailCtrl.text,
          password: passCtrl.text,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isRegister
                ? 'Akun simulasi lokal dibuat.'
                : 'Berhasil masuk dalam mode simulasi lokal.',
          ),
        ),
      );
    } finally {
      nameCtrl.dispose();
      emailCtrl.dispose();
      passCtrl.dispose();
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _backup() async {
    if (_isWorking) return;
    setState(() => _isWorking = true);
    try {
      final time = await context.read<GameStore>().backupToMockCloud();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Snapshot JSON dicadangkan (${formatDate(time)}).',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mencadangkan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _restore() async {
    if (_isWorking) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pulihkan Data?'),
        content: const Text(
          'Seluruh data SQLite di perangkat saat ini akan diganti dengan snapshot JSON cadangan terakhir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _isWorking = true);
    try {
      await context.read<GameStore>().restoreFromMockCloud();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil dipulihkan dari snapshot!')),
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memulihkan cadangan lokal.')),
      );
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session =
        context.select<GameStore, MockUserSession?>((s) => s.session);
    final lastBackup =
        context.select<GameStore, DateTime?>((s) => s.lastBackedUpAt);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.cloud_sync_outlined,
                  size: 18,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Akun & Cadangan (Mode Offline Mock)',
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (session == null) ...[
            Text(
              'Mode Tamu 100% offline aktif. Masuk simulasi untuk menguji ekspor/impor snapshot JSON SQLite lokal.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isWorking
                        ? null
                        : () => _showAuthDialog(isRegister: false),
                    child: const Text('Masuk'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isWorking
                        ? null
                        : () => _showAuthDialog(isRegister: true),
                    child: const Text('Daftar'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              '${session.displayName} (${session.email})',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              lastBackup != null
                  ? 'Cadangan terakhir: ${formatDate(lastBackup)}'
                  : 'Belum ada cadangan JSON tersimpan.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isWorking ? null : _backup,
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: const Text('Cadangkan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isWorking ? null : _restore,
                    icon: const Icon(Icons.cloud_download_outlined, size: 18),
                    label: const Text('Pulihkan'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _isWorking
                  ? null
                  : () => context.read<GameStore>().logoutMock(),
              child: const Text('Keluar dari Simulasi Akun'),
            ),
          ],
        ],
      ),
    );
  }
}

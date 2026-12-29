import 'package:flutter/material.dart';

import '../../../models/user_session.dart';
import '../../../widgets/soft_card.dart';
import '../../auth/login_screen.dart';
import '../../auth/register_screen.dart';
import '../../auth/widgets/auth_form_helpers.dart';
import 'cloud_sync_connected_section.dart';
import 'cloud_sync_guest_section.dart';

class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({
    required this.session,
    this.onOpenLogin,
    this.onOpenRegister,
    this.onLogin,
    this.onRegister,
    this.onBackup,
    this.onRestore,
    this.onLogout,
    super.key,
  });

  final UserSession? session;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onOpenRegister;
  final Future<void> Function(String email, String password)? onLogin;
  final Future<void> Function(String name, String email, String password)?
      onRegister;
  final Future<void> Function()? onBackup;
  final Future<void> Function()? onRestore;
  final Future<void> Function()? onLogout;

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  SyncAction? _activeAction;
  bool get _isBusy => _activeAction != null;

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _runAction(
    SyncAction action,
    Future<void> Function()? callback,
    String successMessage,
  ) async {
    if (_isBusy || callback == null) return;
    setState(() => _activeAction = action);
    try {
      await callback();
      _showSnack(successMessage);
    } catch (error) {
      _showSnack(cleanAuthError(error, 'Terjadi kesalahan. Coba lagi.'));
    } finally {
      if (mounted) setState(() => _activeAction = null);
    }
  }

  Future<void> _confirmRestore() async {
    if (_isBusy || widget.onRestore == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Pulihkan dari Server?'),
        content: const Text(
          'Seluruh data lokal di perangkat ini akan diganti dengan cadangan terbaru dari server.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _runAction(
        SyncAction.restore,
        widget.onRestore,
        'Data berhasil dipulihkan dari server.',
      );
    }
  }

  void _openLogin() {
    if (widget.onOpenLogin != null) return widget.onOpenLogin!();
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => LoginScreen(
          onLogin: widget.onLogin,
          onRegister: widget.onRegister,
        ),
      ),
    );
  }

  void _openRegister() {
    if (widget.onOpenRegister != null) return widget.onOpenRegister!();
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RegisterScreen(
          onRegister: widget.onRegister,
          onLogin: widget.onLogin,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserSession? session = widget.session;
    return SoftCard(
      child: session == null
          ? CloudSyncGuestSection(
              onOpenLogin: _openLogin,
              onOpenRegister: _openRegister,
            )
          : CloudSyncConnectedSection(
              session: session,
              activeAction: _activeAction,
              onBackup: () => _runAction(
                SyncAction.backup,
                widget.onBackup,
                'Data berhasil dicadangkan ke server.',
              ),
              onRestore: _confirmRestore,
              onLogout: () => _runAction(
                SyncAction.logout,
                widget.onLogout,
                'Berhasil keluar. Data lokal tetap tersimpan di perangkat.',
              ),
            ),
    );
  }
}

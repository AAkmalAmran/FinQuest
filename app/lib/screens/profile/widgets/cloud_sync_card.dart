import 'package:flutter/material.dart';

import '../../../models/user_session.dart';
import '../login_screen.dart';

enum _SyncAction { backup, restore, logout }

class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({
    required this.session,
    this.onOpenLogin,
    this.onLogin,
    this.onRegister,
    this.onBackup,
    this.onRestore,
    this.onLogout,
    super.key,
  });

  final UserSession? session;
  final VoidCallback? onOpenLogin;
  final Future<void> Function(String email, String password)? onLogin;
  final Future<void> Function(String name, String email, String password)? onRegister;
  final Future<void> Function()? onBackup;
  final Future<void> Function()? onRestore;
  final Future<void> Function()? onLogout;

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  static final RegExp _prefixRegex = RegExp(
    r'^(ApiException\([^)]*\)|Exception|StateError):\s*',
  );

  _SyncAction? _activeAction;
  bool get _isBusy => _activeAction != null;

  String _formatTimestamp(DateTime ts) {
    final DateTime l = ts.toLocal();
    final String d = l.day.toString().padLeft(2, '0');
    final String m = l.month.toString().padLeft(2, '0');
    final String h = l.hour.toString().padLeft(2, '0');
    final String min = l.minute.toString().padLeft(2, '0');
    return '$d/$m/${l.year} $h:$min';
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _runAction(
    _SyncAction action,
    Future<void> Function()? callback,
    String successMessage,
  ) async {
    if (_isBusy || callback == null) return;
    setState(() => _activeAction = action);
    try {
      await callback();
      _showSnack(successMessage);
    } catch (error) {
      final String msg = error.toString().replaceFirst(_prefixRegex, '');
      _showSnack(msg.isEmpty ? 'Terjadi kesalahan. Coba lagi.' : msg);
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
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Pulihkan')),
        ],
      ),
    );
    if (confirmed == true) {
      await _runAction(_SyncAction.restore, widget.onRestore, 'Data berhasil dipulihkan dari server.');
    }
  }

  void _openAuth() {
    if (widget.onOpenLogin != null) return widget.onOpenLogin!();
    final Future<void> Function(String, String)? onLogin = widget.onLogin;
    if (onLogin == null) return;
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => LoginScreen(onLogin: onLogin, onRegister: widget.onRegister),
      ),
    );
  }

  Widget _icon(_SyncAction action, IconData icon) => _activeAction == action
      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
      : Icon(icon);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final UserSession? session = widget.session;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: session == null ? _buildGuest(scheme, text) : _buildConnected(scheme, text, session),
      ),
    );
  }

  Widget _buildGuest(ColorScheme scheme, TextTheme text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.cloud_outlined, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text('Akun & Cadangan Cloud', style: text.titleMedium)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Data tersimpan otomatis di perangkat ini. Masuk untuk mencadangkan atau memulihkan progres antarperangkat.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: _openAuth,
          icon: const Icon(Icons.login),
          label: const Text('Masuk / Daftar'),
        ),
      ],
    );
  }

  Widget _buildConnected(ColorScheme scheme, TextTheme text, UserSession session) {
    final DateTime? lastBackup = session.lastBackedUpAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(4)),
              child: Icon(Icons.verified_user_outlined, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(child: Text(session.displayName, style: text.titleSmall, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(4)),
                        child: Text('Terhubung', style: text.labelSmall?.copyWith(color: scheme.onSecondaryContainer)),
                      ),
                    ],
                  ),
                  Text(session.email, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: BorderRadius.circular(4)),
          child: Row(
            children: <Widget>[
              Icon(lastBackup != null ? Icons.cloud_done_outlined : Icons.cloud_off_outlined, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lastBackup != null ? 'Terakhir dicadangkan: ${_formatTimestamp(lastBackup)}' : 'Belum pernah dicadangkan ke server.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: _isBusy ? null : () => _runAction(_SyncAction.backup, widget.onBackup, 'Data berhasil dicadangkan ke server.'),
          icon: _icon(_SyncAction.backup, Icons.cloud_upload_outlined),
          label: const Text('Cadangkan ke Server'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: _isBusy ? null : _confirmRestore,
          icon: _icon(_SyncAction.restore, Icons.cloud_download_outlined),
          label: const Text('Pulihkan dari Server'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: scheme.error),
          onPressed: _isBusy ? null : () => _runAction(_SyncAction.logout, widget.onLogout, 'Berhasil keluar. Data lokal tetap tersimpan di perangkat.'),
          icon: _icon(_SyncAction.logout, Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}

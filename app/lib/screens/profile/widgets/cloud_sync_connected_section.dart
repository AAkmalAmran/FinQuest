import 'package:flutter/material.dart';

import '../../../models/user_session.dart';

enum SyncAction { backup, restore, logout }

class CloudSyncConnectedSection extends StatelessWidget {
  const CloudSyncConnectedSection({
    required this.session,
    required this.activeAction,
    required this.onBackup,
    required this.onRestore,
    required this.onLogout,
    super.key,
  });

  final UserSession session;
  final SyncAction? activeAction;
  final VoidCallback onBackup;
  final VoidCallback onRestore;
  final VoidCallback onLogout;

  bool get _isBusy => activeAction != null;

  String _formatTimestamp(DateTime ts) {
    final l = ts.toLocal();
    final d = l.day.toString().padLeft(2, '0');
    final m = l.month.toString().padLeft(2, '0');
    final h = l.hour.toString().padLeft(2, '0');
    final min = l.minute.toString().padLeft(2, '0');
    return '$d/$m/${l.year} $h:$min';
  }

  Widget _icon(SyncAction action, IconData icon) => activeAction == action
      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
      : Icon(icon);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lastBackup = session.lastBackedUpAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.verified_user_outlined, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(session.displayName, style: text.titleSmall, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Terhubung',
                          style: text.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    session.email,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                lastBackup != null ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lastBackup != null
                      ? 'Terakhir dicadangkan: ${_formatTimestamp(lastBackup)}'
                      : 'Belum pernah dicadangkan ke server.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: _isBusy ? null : onBackup,
          icon: _icon(SyncAction.backup, Icons.cloud_upload_outlined),
          label: const Text('Cadangkan ke Server'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: _isBusy ? null : onRestore,
          icon: _icon(SyncAction.restore, Icons.cloud_download_outlined),
          label: const Text('Pulihkan dari Server'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: scheme.error,
          ),
          onPressed: _isBusy ? null : onLogout,
          icon: _icon(SyncAction.logout, Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}

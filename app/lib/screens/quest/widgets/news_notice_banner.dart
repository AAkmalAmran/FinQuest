import 'package:flutter/material.dart';

import '../../../models/game_results.dart';

/// Displays fallback or error status for NewsAPI loading with an inline retry action.
class NewsNoticeBanner extends StatelessWidget {
  const NewsNoticeBanner({
    super.key,
    required this.notice,
    required this.kind,
    required this.onRetry,
  });

  final String notice;
  final NewsNoticeKind kind;
  final VoidCallback onRetry;

  bool get _isErrorKind =>
      kind == NewsNoticeKind.unauthorized ||
      kind == NewsNoticeKind.rateLimited ||
      kind == NewsNoticeKind.httpError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bgColor =
        _isErrorKind ? scheme.errorContainer : scheme.primaryContainer;
    final fgColor =
        _isErrorKind ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    final icon = switch (kind) {
      NewsNoticeKind.offline => Icons.wifi_off_rounded,
      NewsNoticeKind.timeout => Icons.schedule_rounded,
      NewsNoticeKind.unauthorized => Icons.key_off_rounded,
      NewsNoticeKind.rateLimited => Icons.hourglass_disabled_rounded,
      NewsNoticeKind.httpError => Icons.warning_amber_rounded,
      _ => Icons.info_outline,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fgColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              notice,
              style: theme.textTheme.bodySmall?.copyWith(color: fgColor),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: fgColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

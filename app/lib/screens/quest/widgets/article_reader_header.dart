import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/soft_card.dart';

/// Top drag handle, category pill, source label, and close button for article reader modal.
class ArticleReaderHeader extends StatelessWidget {
  const ArticleReaderHeader({
    super.key,
    required this.category,
    required this.sourceName,
    required this.onClose,
  });

  final String category;
  final String sourceName;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: game.outlineSubtle,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        Row(
          children: [
            StatPillBadge(
              label: category,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              compact: true,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                sourceName,
                style: theme.textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
              tooltip: 'Tutup',
            ),
          ],
        ),
      ],
    );
  }
}

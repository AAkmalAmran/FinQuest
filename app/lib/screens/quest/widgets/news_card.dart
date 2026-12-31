import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/news_article.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.article,
    required this.isClaimed,
    required this.onTap,
  });

  final NewsArticle article;
  final bool isClaimed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatPillBadge(
                      label: article.category,
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      compact: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (isClaimed)
                  StatPillBadge(
                    label: 'Sudah Diklaim',
                    icon: Icons.check_circle_outline,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    compact: true,
                  )
                else
                  StatPillBadge(
                    label: '+50 Buff ATK',
                    icon: Icons.bolt,
                    backgroundColor: game.buffBadgeFill,
                    foregroundColor: game.buffBadgeText,
                    compact: true,
                  ),
              ],
            ),
            if (article.imageUrl != null && article.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl!,
                  height: 136,
                  width: double.infinity,
                  memCacheHeight: 180,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(
                    height: 136,
                    color: game.surfaceInput,
                    child: Center(
                      child: Icon(
                        Icons.newspaper_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  errorWidget: (_, _, _) => Container(
                    height: 96,
                    color: game.surfaceInput,
                    child: Center(
                      child: Icon(
                        Icons.article_outlined,
                        size: 32,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              article.title,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              article.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${article.sourceName} • ${formatShortDate(article.publishedAt)}',
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isClaimed ? 'Baca Lagi >' : 'Baca & Klaim >',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

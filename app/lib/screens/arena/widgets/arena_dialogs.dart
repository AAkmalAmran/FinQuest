import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_results.dart';
import '../../../models/monster.dart';
import '../../../widgets/soft_card.dart';

Future<String?> showMonsterPickerSheet(
  BuildContext context,
  List<Monster> monsters,
  String activeId,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      final game = theme.extension<GameColors>()!;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pilih Monster Boros', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...monsters.map((m) {
                final isCurrent = m.id == activeId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    tileColor: isCurrent
                        ? scheme.primaryContainer
                        : game.surfaceInput,
                    leading: CircleAvatar(
                      backgroundColor: game.monsterStageBg,
                      child: Image.asset(
                        m.assetImagePath,
                        width: 28,
                        height: 28,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.pest_control_outlined,
                          color: game.monsterHpFill,
                        ),
                      ),
                    ),
                    title: Text(m.name, style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      'HP ${m.currentHp}/${m.maxHp} • ${m.description}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isCurrent
                        ? Icon(Icons.check_circle, color: scheme.primary)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(m.id),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showArenaVictoryDialog(BuildContext context, SavingResult result) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final game = theme.extension<GameColors>()!;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.emoji_events, color: game.goldBadgeText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Kemenangan!',
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${result.defeatedMonsterName} berhasil dikalahkan!',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            StatPillBadge(
              label: '+${result.goldEarned} Gold',
              icon: Icons.monetization_on_outlined,
              backgroundColor: game.goldBadgeFill,
              foregroundColor: game.goldBadgeText,
            ),
            const SizedBox(height: 8),
            Text(
              'Total EXP didapat: +${result.expEarned} XP${result.leveledUp ? "\nNaik ke Level ${result.newLevel}!" : ""}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(
            result.adventureCompleted
                ? 'Lanjutkan'
                : 'Lawan Monster Berikutnya',
          ),
        ),
      ],
    ),
  );
}

Future<void> showArenaLevelDownDialog(BuildContext context, int newLevel) {
  final theme = Theme.of(context);
  final game = theme.extension<GameColors>()!;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.heart_broken_outlined, color: game.monsterHpText),
          const SizedBox(width: 8),
          const Expanded(child: Text('HP Pahlawan Habis!')),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(
          'Pengeluaran berlebih membuat HP mencapai 0. Pahlawan bangkit kembali dengan 100 HP pada Level $newLevel. Ayo jaga anggaran harian!',
          style: theme.textTheme.bodyMedium,
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );
}

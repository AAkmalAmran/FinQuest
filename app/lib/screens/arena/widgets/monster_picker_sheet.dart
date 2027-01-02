import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';

/// Scroll-controlled bottom sheet to switch the active monster.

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

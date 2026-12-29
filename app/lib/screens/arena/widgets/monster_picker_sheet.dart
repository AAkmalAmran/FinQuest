import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';

/// Opens the "Pilih Monster Boros" bottom sheet and returns the selected
/// monster id, or `null` when dismissed.
Future<String?> showMonsterPickerSheet(
  BuildContext context, {
  required List<Monster> monsters,
  required String activeId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) =>
        _MonsterPickerSheet(monsters: monsters, activeId: activeId),
  );
}

class _MonsterPickerSheet extends StatelessWidget {
  const _MonsterPickerSheet({required this.monsters, required this.activeId});

  final List<Monster> monsters;
  final String activeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            for (final m in monsters)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tileColor: m.id == activeId
                      ? scheme.primaryContainer
                      : game.surfaceInput,
                  leading: CircleAvatar(
                    backgroundColor: game.monsterStageBg,
                    child: Image.asset(
                      m.assetImagePath,
                      width: 28,
                      height: 28,
                      filterQuality: FilterQuality.medium,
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
                  trailing: m.id == activeId
                      ? Icon(
                          Icons.check_circle,
                          color: scheme.primary,
                          semanticLabel: 'Sedang dilawan',
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(m.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

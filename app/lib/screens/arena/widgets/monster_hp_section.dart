import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/monster.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/hp_bar.dart';

/// Monster HP bar (red per `DESIGN.md`) plus the saving still needed for the
/// finishing blow, accounting for the active quest buff and equipment ATK
/// (`damage = amount ~/ 1000 + attackBuff + equipmentBonusAtk`).
class MonsterHpSection extends StatelessWidget {
  const MonsterHpSection({
    required this.monster,
    this.attackBuff = 0,
    this.equipmentBonusAtk = 0,
    super.key,
  });

  final Monster monster;
  final int attackBuff;
  final int equipmentBonusAtk;

  /// Smallest saving (whole Rupiah) whose damage defeats the monster.
  static int savingNeeded({
    required int monsterHp,
    required int attackBuff,
    required int equipmentBonusAtk,
  }) {
    if (monsterHp <= 0) return 0;
    final baseNeeded = max(1, monsterHp - attackBuff - equipmentBonusAtk);
    return baseNeeded * 1000;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final needed = savingNeeded(
      monsterHp: monster.currentHp,
      attackBuff: attackBuff,
      equipmentBonusAtk: equipmentBonusAtk,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: game.outlineSubtle),
        const SizedBox(height: 12),
        HpBar(
          label: 'HP Monster',
          icon: Icons.pest_control_outlined,
          current: monster.currentHp,
          max: monster.maxHp,
          fillColor: game.monsterHpFill,
          labelColor: game.monsterHpText,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.flag_outlined,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Kalahkan dengan tabungan ${formatRupiah(needed)}',
                style: tabularStyle(
                  theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// End-of-adventure state shown after the last Monster Boros (FR4).
class AdventureCompletedBanner extends StatelessWidget {
  const AdventureCompletedBanner({
    required this.onSwitchMonster,
    required this.onRestartAdventure,
    super.key,
  });

  final VoidCallback onSwitchMonster;
  final VoidCallback onRestartAdventure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: game.goldBadgeFill,
          child: Icon(
            Icons.emoji_events_outlined,
            size: 32,
            color: game.goldBadgeText,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Semua Monster Boros Dikalahkan!',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          'Mulai petualangan baru atau pilih monster untuk dilawan lagi.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onSwitchMonster,
                child: const Text('Pilih Monster'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRestartAdventure,
                icon: const Icon(Icons.replay),
                label: const Text(
                  'Mulai Petualangan Baru',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

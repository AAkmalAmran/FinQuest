import 'package:finquest/core/theme/app_theme.dart';
import 'package:finquest/models/equipment_item.dart';
import 'package:finquest/models/game_state.dart';
import 'package:finquest/widgets/hero_avatar.dart';
import 'package:finquest/widgets/soft_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HeroAvatar and StatPillBadge render under Clean M3 AppTheme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: Builder(
          builder: (context) {
            final game = Theme.of(context).extension<GameColors>()!;
            return Scaffold(
              body: SoftCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HeroAvatar(
                      equippedArmorId: 'armor_tunic',
                      equippedHeadgearId: 'headgear_bandana',
                      equippedWeaponId: 'weapon_wooden_shield',
                    ),
                    StatPillBadge(
                      label: '\$ 150',
                      backgroundColor: game.goldBadgeFill,
                      foregroundColor: game.goldBadgeText,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(HeroAvatar), findsOneWidget);
    expect(find.text('\$ 150'), findsOneWidget);
  });

  test('GameState default starter equipment and bonus calculations work', () {
    final initial = GameState.initial('2026-12-09');
    expect(initial.ownedItems, EquipmentCatalog.starterItemIds);
    expect(initial.equippedArmor, 'armor_tunic');
    expect(initial.equippedHeadgear, 'headgear_bandana');
    expect(initial.equippedWeapon, 'weapon_wooden_shield');
    expect(initial.equipmentBonusAtk, 5);
    expect(initial.shieldPercent, 15);
  });
}

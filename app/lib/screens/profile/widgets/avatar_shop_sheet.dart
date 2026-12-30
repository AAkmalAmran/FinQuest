import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/game_state.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/hero_avatar.dart';
import 'equipment_shop_section.dart';

Future<void> showAvatarShopSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const AvatarShopSheet(),
  );
}

class AvatarShopSheet extends StatelessWidget {
  const AvatarShopSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = theme.extension<GameColors>()!;
    final state = context.select<GameStore, GameState>((s) => s.gameState);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: ScaffoldMessenger(
          child: Scaffold(
            backgroundColor: game.surfaceCard,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                  child: Row(
                    children: [
                      HeroAvatar(
                        equippedArmorId: state.equippedArmor,
                        equippedHeadgearId: state.equippedHeadgear,
                        equippedWeaponId: state.equippedWeapon,
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Toko Perlengkapan',
                              style: theme.textTheme.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Level ${state.level} • +${state.equipmentBonusAtk} ATK • ${state.shieldPercent}% Tameng',
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        tooltip: 'Tutup',
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: EquipmentShopSection(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

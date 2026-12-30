import 'package:flutter/material.dart';

import '../models/equipment_item.dart';

class HeroAvatar extends StatelessWidget {
  const HeroAvatar({
    super.key,
    required this.equippedArmorId,
    required this.equippedHeadgearId,
    required this.equippedWeaponId,
    this.size = 52,
    this.backgroundColor,
    this.showBackground = true,
  });

  final String? equippedArmorId;
  final String? equippedHeadgearId;
  final String? equippedWeaponId;
  final double size;
  final Color? backgroundColor;

  /// When false, the hero is drawn without the circle or its clipping.
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final armor = EquipmentCatalog.findById(equippedArmorId);
    final headgear = EquipmentCatalog.findById(equippedHeadgearId);
    final weapon = EquipmentCatalog.findById(equippedWeaponId);

    final layers = Stack(
      fit: StackFit.expand,
      children: [
        _buildBaseBody(context),
        if (armor != null) _buildEquipmentLayer(armor),
        if (headgear != null) _buildEquipmentLayer(headgear),
        if (weapon != null) _buildEquipmentLayer(weapon),
      ],
    );
    if (!showBackground) return SizedBox.square(dimension: size, child: layers);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? scheme.primaryContainer,
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(size * 0.06),
      child: layers,
    );
  }

  Widget _buildBaseBody(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.asset(
      EquipmentCatalog.baseBodyPrimaryAsset,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, _, _) {
        return Image.asset(
          EquipmentCatalog.baseBodyFallbackAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, _, _) {
            return Center(
              child: Icon(
                Icons.person_outline,
                size: size * 0.55,
                color: scheme.onPrimaryContainer,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEquipmentLayer(EquipmentItem item) {
    return Image.asset(
      item.assetPath,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, _, _) => const SizedBox.shrink(),
    );
  }
}

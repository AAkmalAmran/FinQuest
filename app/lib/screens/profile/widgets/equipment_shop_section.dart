import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/equipment_item.dart';
import '../../../models/game_state.dart';
import '../../../providers/game_store.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class EquipmentShopSection extends StatefulWidget {
  const EquipmentShopSection({super.key});

  @override
  State<EquipmentShopSection> createState() => _EquipmentShopSectionState();
}

class _EquipmentShopSectionState extends State<EquipmentShopSection> {
  EquipmentSlot _selectedSlot = EquipmentSlot.armor;

  Future<void> _onItemAction(EquipmentItem item, GameState state) async {
    final store = context.read<GameStore>();
    final isEquipped = switch (item.slot) {
      EquipmentSlot.armor => state.equippedArmor == item.id,
      EquipmentSlot.headgear => state.equippedHeadgear == item.id,
      EquipmentSlot.weapon => state.equippedWeapon == item.id,
    };

    if (isEquipped) {
      await store.equipItem(item.slot, null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} dilepas.')),
      );
      return;
    }

    if (state.ownedItems.contains(item.id)) {
      await store.equipItem(item.slot, item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} dipasang!')),
      );
      return;
    }

    if (state.gold < item.price) {
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Beli Equipment?'),
        content: Text(
          'Tukar ${item.price} Gold untuk membuka dan memasang "${item.name}" (${item.statSummary})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Beli'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final result = await store.purchaseEquipment(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;
    final state = context.select<GameStore, GameState>((s) => s.gameState);
    final items = EquipmentCatalog.bySlot(_selectedSlot);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Toko & Ganti Equipment',
                style: theme.textTheme.titleMedium,
              ),
            ),
            StatPillBadge(
              label: '\$ ${state.gold} Gold',
              backgroundColor: game.goldBadgeFill,
              foregroundColor: game.goldBadgeText,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: EquipmentSlot.values.map((slot) {
              final selected = _selectedSlot == slot;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(
                    slot.icon,
                    size: 16,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(slot.label),
                  selected: selected,
                  selectedColor: scheme.primaryContainer,
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        ...items.map((item) {
          final isOwned = state.ownedItems.contains(item.id);
          final isEquipped = switch (item.slot) {
            EquipmentSlot.armor => state.equippedArmor == item.id,
            EquipmentSlot.headgear => state.equippedHeadgear == item.id,
            EquipmentSlot.weapon => state.equippedWeapon == item.id,
          };
          final canAfford = state.gold >= item.price;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SoftCard(
              padding: const EdgeInsets.all(14),
              border: isEquipped
                  ? Border.all(color: scheme.primary, width: 1.5)
                  : null,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isEquipped
                          ? scheme.primaryContainer
                          : game.surfaceInput,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      item.assetPath,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, _, _) => Icon(
                        item.slot.icon,
                        size: 28,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          item.description,
                          style: theme.textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (item.bonusAtk > 0)
                              StatPillBadge(
                                label: '+${item.bonusAtk} ATK',
                                backgroundColor: game.buffBadgeFill,
                                foregroundColor: game.buffBadgeText,
                                compact: true,
                              ),
                            if (item.shieldPercent > 0)
                              StatPillBadge(
                                label: '+${item.shieldPercent}% Tameng',
                                backgroundColor: game.xpBadgeFill,
                                foregroundColor: game.xpBadgeText,
                                compact: true,
                              ),
                            if (item.bonusAtk == 0 && item.shieldPercent == 0)
                              StatPillBadge(
                                label: 'Kosmetik',
                                backgroundColor: game.xpBadgeFill,
                                foregroundColor: game.xpBadgeText,
                                compact: true,
                              ),
                            if (!isOwned)
                              StatPillBadge(
                                label: '${item.price} Gold',
                                backgroundColor: game.goldBadgeFill,
                                foregroundColor: game.goldBadgeText,
                                compact: true,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _EquipmentActionPill(
                    isEquipped: isEquipped,
                    isOwned: isOwned,
                    canAfford: canAfford,
                    onPressed: () => _onItemAction(item, state),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _EquipmentActionPill extends StatelessWidget {
  const _EquipmentActionPill({
    required this.isEquipped,
    required this.isOwned,
    required this.canAfford,
    required this.onPressed,
  });

  final bool isEquipped;
  final bool isOwned;
  final bool canAfford;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    if (isEquipped) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(78, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: const StadiumBorder(),
        ),
        child: const Text('Dipakai'),
      );
    }

    if (isOwned) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(78, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
        ),
        child: const Text('Pasang'),
      );
    }

    if (canAfford) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(78, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
        ),
        child: Text('Beli', style: tabularStyle(null)),
      );
    }

    return FilledButton(
      onPressed: null,
      style: FilledButton.styleFrom(
        minimumSize: const Size(78, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: const StadiumBorder(),
        disabledBackgroundColor: game.buttonDisabledFill,
        disabledForegroundColor: game.buttonDisabledText,
      ),
      child: const Text('Kurang'),
    );
  }
}

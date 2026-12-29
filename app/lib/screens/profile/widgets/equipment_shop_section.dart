import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/equipment_item.dart';
import '../../../models/game_state.dart';
import '../../../providers/game_store.dart';
import '../../../widgets/soft_card.dart';
import 'equipment_shop_item_card.dart';

class EquipmentShopSection extends StatefulWidget {
  const EquipmentShopSection({super.key});

  @override
  State<EquipmentShopSection> createState() => _EquipmentShopSectionState();
}

class _EquipmentShopSectionState extends State<EquipmentShopSection> {
  EquipmentSlot _selectedSlot = EquipmentSlot.armor;
  String? _processingItemId;
  bool _isConfirming = false;

  bool get _isBusy => _processingItemId != null || _isConfirming;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onItemAction(EquipmentItem item, GameState state) async {
    if (_isBusy) return;
    final store = context.read<GameStore>();
    final isEquipped = switch (item.slot) {
      EquipmentSlot.armor => state.equippedArmor == item.id,
      EquipmentSlot.headgear => state.equippedHeadgear == item.id,
      EquipmentSlot.weapon => state.equippedWeapon == item.id,
    };

    if (isEquipped || state.ownedItems.contains(item.id)) {
      setState(() => _processingItemId = item.id);
      try {
        await store.equipItem(item.slot, isEquipped ? null : item.id);
        _showMessage(
          isEquipped ? '${item.name} dilepas.' : '${item.name} dipasang!',
        );
      } catch (_) {
        _showMessage('Gagal memperbarui equipment. Coba lagi.');
      } finally {
        if (mounted) setState(() => _processingItemId = null);
      }
      return;
    }

    if (state.gold < item.price) {
      _showMessage('Gold belum cukup untuk membeli ${item.name}.');
      return;
    }

    setState(() => _isConfirming = true);
    final bool? confirm;
    try {
      confirm = await showDialog<bool>(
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
    } finally {
      if (mounted) setState(() => _isConfirming = false);
    }

    if (confirm != true || !mounted) return;
    setState(() => _processingItemId = item.id);
    try {
      final result = await store.purchaseEquipment(item);
      _showMessage(result.message);
    } catch (_) {
      _showMessage('Gagal membeli equipment. Coba lagi.');
    } finally {
      if (mounted) setState(() => _processingItemId = null);
    }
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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              'Toko & Ganti Equipment',
              style: theme.textTheme.titleMedium,
            ),
            StatPillBadge(
              label: '${state.gold} Gold',
              icon: Icons.monetization_on_outlined,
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
            child: EquipmentShopItemCard(
              item: item,
              isOwned: isOwned,
              isEquipped: isEquipped,
              canAfford: canAfford,
              goldShortfall: canAfford ? 0 : item.price - state.gold,
              isBusy: _isBusy,
              isProcessing: _processingItemId == item.id,
              onAction: () => _onItemAction(item, state),
            ),
          );
        }),
      ],
    );
  }
}

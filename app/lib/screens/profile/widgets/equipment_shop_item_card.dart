import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/equipment_item.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/soft_card.dart';

class EquipmentShopItemCard extends StatelessWidget {
  const EquipmentShopItemCard({
    super.key,
    required this.item,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.goldShortfall,
    required this.isBusy,
    required this.isProcessing,
    required this.onAction,
  });

  final EquipmentItem item;
  final bool isOwned;
  final bool isEquipped;
  final bool canAfford;
  final int goldShortfall;
  final bool isBusy;
  final bool isProcessing;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return SoftCard(
      padding: const EdgeInsets.all(14),
      border: isEquipped
          ? Border.all(color: scheme.primary, width: 1.5)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    Text(
                      item.name,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                            icon: Icons.monetization_on_outlined,
                            backgroundColor: game.goldBadgeFill,
                            foregroundColor: game.goldBadgeText,
                            compact: true,
                          ),
                      ],
                    ),
                    if (!isOwned && !canAfford) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Kurang $goldShortfall Gold lagi',
                        style: tabularStyle(
                          theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _EquipmentActionPill(
                isEquipped: isEquipped,
                isOwned: isOwned,
                canAfford: canAfford,
                isBusy: isBusy,
                isProcessing: isProcessing,
                onPressed: onAction,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EquipmentActionPill extends StatelessWidget {
  const _EquipmentActionPill({
    required this.isEquipped,
    required this.isOwned,
    required this.canAfford,
    required this.isBusy,
    required this.isProcessing,
    required this.onPressed,
  });

  final bool isEquipped;
  final bool isOwned;
  final bool canAfford;
  final bool isBusy;
  final bool isProcessing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final game = Theme.of(context).extension<GameColors>()!;
    const buttonSize = Size(82, 48);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    final callback = isBusy ? null : onPressed;

    Widget labelOrSpinner(String label) {
      if (!isProcessing) return Text(label, style: tabularStyle(null));
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (isEquipped) {
      return FilledButton(
        onPressed: callback,
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: const StadiumBorder(),
        ),
        child: labelOrSpinner('Dipakai'),
      );
    }

    if (isOwned) {
      return OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
        ),
        child: labelOrSpinner('Pasang'),
      );
    }

    if (canAfford) {
      return OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.5),
        ),
        child: labelOrSpinner('Beli'),
      );
    }

    return FilledButton(
      onPressed: null,
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: const StadiumBorder(),
        disabledBackgroundColor: game.buttonDisabledFill,
        disabledForegroundColor: game.buttonDisabledText,
      ),
      child: const Text('Kurang'),
    );
  }
}

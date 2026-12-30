import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/wallet.dart';

class WalletIconPicker extends StatelessWidget {
  const WalletIconPicker({
    required this.selected,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final WalletIcon selected;
  final bool enabled;
  final ValueChanged<WalletIcon> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: WalletIcon.values.map((item) {
          final isSelected = item == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: Icon(
                item.icon,
                size: 18,
                color: isSelected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              label: Text(item.label),
              selected: isSelected,
              selectedColor: scheme.primaryContainer,
              onSelected: enabled ? (_) => onSelected(item) : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class WalletColorPicker extends StatelessWidget {
  const WalletColorPicker({
    required this.selected,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final WalletColor selected;
  final bool enabled;
  final ValueChanged<WalletColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: WalletColor.values.map((color) {
        final palette = AppColors.walletPalette(color, theme.brightness);
        final isSelected = color == selected;
        return Semantics(
          button: true,
          selected: isSelected,
          label: 'Warna ${color.label}',
          child: SizedBox(
            width: 48,
            height: 48,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled ? () => onSelected(color) : null,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: palette.fill,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: scheme.onSurface, width: 2.5)
                        : null,
                  ),
                  child: isSelected
                      ? Icon(Icons.check, size: 18, color: palette.foreground)
                      : null,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

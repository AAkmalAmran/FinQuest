import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Animated segmented switch between "Tabungan" and "Pengeluaran".
class TransactionModeToggle extends StatelessWidget {
  const TransactionModeToggle({
    required this.isSaving,
    required this.onChanged,
    super.key,
  });

  final bool isSaving;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final game = Theme.of(context).extension<GameColors>()!;
    final dur = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: game.surfaceInput,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isSaving ? Alignment.centerLeft : Alignment.centerRight,
            duration: dur,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _buildSegment(
                context,
                'Tabungan',
                Icons.shield_outlined,
                isSaving,
                dur,
                () => onChanged(true),
              ),
              _buildSegment(
                context,
                'Pengeluaran',
                Icons.account_balance_wallet_outlined,
                !isSaving,
                dur,
                () => onChanged(false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    String label,
    IconData icon,
    bool active,
    Duration dur,
    VoidCallback onTap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                end: active ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              duration: dur,
              builder: (context, fg, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: fg),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

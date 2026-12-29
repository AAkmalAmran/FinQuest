import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'nav_tab_item.dart';

class FinQuestBottomNavBar extends StatelessWidget {
  const FinQuestBottomNavBar({
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onQuickAdd,
    this.hasPendingQuest = false,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onQuickAdd;
  final bool hasPendingQuest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final game = Theme.of(context).extension<GameColors>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: game.surfaceCard,
        border: Border(top: BorderSide(color: game.outlineSubtle)),
        boxShadow: [
          BoxShadow(color: game.cardShadow, blurRadius: 14, offset: const Offset(0, -3)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            SizedBox(
              height: 68,
              child: Row(
                children: [
                  Expanded(
                    child: NavTabItem(
                      label: 'Arena',
                      icon: Icons.shield_outlined,
                      selectedIcon: Icons.shield,
                      selected: selectedIndex == 0,
                      onTap: () => onSelectTab(0),
                    ),
                  ),
                  Expanded(
                    child: NavTabItem(
                      label: 'Riwayat',
                      icon: Icons.calendar_month_outlined,
                      selectedIcon: Icons.calendar_month,
                      selected: selectedIndex == 1,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: NavTabItem(
                      label: 'Quest',
                      icon: Icons.article_outlined,
                      selectedIcon: Icons.article,
                      selected: selectedIndex == 2,
                      showBadgeDot: hasPendingQuest,
                      onTap: () => onSelectTab(2),
                    ),
                  ),
                  Expanded(
                    child: NavTabItem(
                      label: 'Profil',
                      icon: Icons.person_outline,
                      selectedIcon: Icons.person,
                      selected: selectedIndex == 3,
                      onTap: () => onSelectTab(3),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -20,
              child: Semantics(
                button: true,
                label: 'Catat Transaksi',
                child: Tooltip(
                  message: 'Catat Transaksi',
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: game.surfaceCard,
                      boxShadow: [
                        BoxShadow(color: game.cardShadow, blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Material(
                      color: scheme.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onQuickAdd,
                        child: Icon(Icons.add, size: 28, color: scheme.onPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

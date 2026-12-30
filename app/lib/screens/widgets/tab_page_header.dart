import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/game_state.dart';
import '../../providers/game_store.dart';
import '../../widgets/hero_avatar.dart';
import '../../widgets/soft_card.dart';
import '../profile/widgets/avatar_shop_sheet.dart';
import '../profile/widgets/budget_settings_sheet.dart';
import '../settings/settings_screen.dart';
import '../wallet/wallet_list_screen.dart';
import 'origin_aware_menu.dart';

enum _HeaderMenuAction { wallet, shop, budget, settings }

class TabPageHeader extends StatelessWidget {
  const TabPageHeader({
    required this.title,
    required this.state,
    this.useSettingsAction = false,
    super.key,
  });

  final String title;
  final GameState state;
  final bool useSettingsAction;

  Future<void> _openAvatarMenu(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(buttonContext).context.findRenderObject()! as RenderBox;
    final rect = Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: overlay),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
    );

    final action = await showOriginAwareMenu<_HeaderMenuAction>(
      context: buttonContext,
      anchorRect: rect,
      items: const [
        OriginAwareMenuItem(value: _HeaderMenuAction.wallet, label: 'Dompet', icon: Icons.account_balance_wallet_outlined),
        OriginAwareMenuItem(value: _HeaderMenuAction.shop, label: 'Toko', icon: Icons.storefront_outlined),
        OriginAwareMenuItem(value: _HeaderMenuAction.budget, label: 'Atur Batas', icon: Icons.tune_rounded),
        OriginAwareMenuItem(value: _HeaderMenuAction.settings, label: 'Pengaturan', icon: Icons.settings_outlined),
      ],
    );

    if (!buttonContext.mounted || action == null) return;

    switch (action) {
      case _HeaderMenuAction.wallet:
        await Navigator.of(buttonContext).push<void>(
          MaterialPageRoute<void>(builder: (_) => const WalletListScreen()),
        );
      case _HeaderMenuAction.shop:
        await showAvatarShopSheet(buttonContext);
      case _HeaderMenuAction.budget:
        final budgets = buttonContext.read<GameStore>().budgets;
        final saved = await showModalBottomSheet<bool>(
          context: buttonContext,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => BudgetSettingsSheet(budgets: budgets),
        );
        if (saved == true && buttonContext.mounted) {
          ScaffoldMessenger.of(buttonContext)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Batas anggaran harian diperbarui.')));
        }
      case _HeaderMenuAction.settings:
        await Navigator.of(buttonContext).push<void>(
          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = theme.extension<GameColors>()!;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${state.heroName}',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: theme.textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        StatPillBadge(
          label: '${state.gold}',
          icon: Icons.monetization_on_outlined,
          backgroundColor: game.goldBadgeFill,
          foregroundColor: game.goldBadgeText,
          compact: true,
        ),
        const SizedBox(width: 6),
        if (useSettingsAction)
          Semantics(
            button: true,
            label: 'Pengaturan',
            child: Tooltip(
              message: 'Pengaturan',
              child: SizedBox(
                width: 48,
                height: 48,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 23,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          Icons.settings_outlined,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Builder(
            builder: (buttonContext) => Semantics(
              button: true,
              label: 'Menu Pahlawan',
              child: Tooltip(
                message: 'Menu Pahlawan',
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _openAvatarMenu(buttonContext),
                      child: Center(
                        child: HeroAvatar(
                          equippedArmorId: state.equippedArmor,
                          equippedHeadgearId: state.equippedHeadgear,
                          equippedWeaponId: state.equippedWeapon,
                          size: 46,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

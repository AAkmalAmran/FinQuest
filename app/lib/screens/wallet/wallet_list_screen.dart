import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/wallet.dart';
import '../../providers/game_store.dart';
import '../../utils/formatters.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/soft_card.dart';
import 'widgets/wallet_card.dart';
import 'widgets/wallet_form_sheet.dart';

class WalletListScreen extends StatelessWidget {
  const WalletListScreen({super.key});

  Future<void> _openCreate(BuildContext context, int count) async {
    if (count >= Wallet.maxWallets) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Maksimal ${Wallet.maxWallets} dompet tercapai.'),
          ),
        );
      return;
    }
    final saved = await showWalletFormSheet(context);
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Dompet berhasil ditambahkan.')));
    }
  }

  Future<void> _openEdit(
    BuildContext context,
    Wallet wallet, {
    required bool canDelete,
  }) async {
    final saved = await showWalletFormSheet(
      context,
      existing: wallet,
      canDelete: canDelete,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Perubahan dompet disimpan.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final wallets = context.select<GameStore, List<Wallet>>((s) => s.wallets);
    final balances = context.select<GameStore, Map<String, int>>((s) => s.walletBalances);
    final totalMain = context.select<GameStore, int>((s) => s.totalMainBalance);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Dompet / Rekening')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openCreate(context, wallets.length),
        tooltip: 'Tambah Dompet',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ResponsiveBody(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SoftCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Utama',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatRupiah(totalMain),
                            style: tabularStyle(theme.textTheme.headlineMedium),
                          ),
                        ],
                      ),
                    ),
                    StatPillBadge(
                      label: '${wallets.length}/${Wallet.maxWallets} Limit',
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      compact: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Daftar Dompet / Rekening Anda',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  itemCount: wallets.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (ctx, index) {
                    final wallet = wallets[index];
                    final balance = balances[wallet.id] ?? wallet.initialBalance;
                    return WalletCard(
                      wallet: wallet,
                      balance: balance,
                      onTap: () => _openEdit(
                        context,
                        wallet,
                        canDelete: wallets.length > 1,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../state/game_store.dart';
import 'profile/widgets/cloud_sync_card.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({required this.store, super.key});

  final GameStore store;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<String> _titles = <String>[
    'Arena FinQuest',
    'Riwayat Transaksi',
    'Misi Harian',
    'Profil Pahlawan',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, _) {
        final GameStore store = widget.store;
        return Scaffold(
          appBar: AppBar(title: Text(_titles[_selectedIndex])),
          body: !store.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: <Widget>[
                        _buildPlaceholderTab(
                          scheme,
                          text,
                          Icons.shield_outlined,
                          'Arena Pertarungan',
                          'Data SQLite lokal siap dipakai offline tanpa login. UI lengkap Arena sedang disiapkan Member 3.',
                          store,
                        ),
                        _buildPlaceholderTab(
                          scheme,
                          text,
                          Icons.receipt_long_outlined,
                          'Riwayat Transaksi (${store.transactionCount})',
                          'Daftar transaksi, detail, edit, dan urungkan sedang disiapkan Member 4.',
                          store,
                        ),
                        _buildPlaceholderTab(
                          scheme,
                          text,
                          Icons.task_alt_outlined,
                          'Misi Harian (Quest)',
                          'Berita bisnis NewsAPI & klaim +50 ATK buff sedang disiapkan Member 2.',
                          store,
                        ),
                        _buildProfileTab(scheme, text, store),
                      ],
                    ),
                  ),
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) => setState(() => _selectedIndex = index),
            destinations: const <NavigationDestination>[
              NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Arena'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Riwayat'),
              NavigationDestination(icon: Icon(Icons.task_alt_outlined), label: 'Quest'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroSummaryCard(ColorScheme scheme, TextTheme text, GameStore store) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('${store.heroName} • LV. ${store.level}', style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              'HP ${store.hp}/${store.maxHp}  •  ${store.gold} Gold  •  ${store.transactionCount} transaksi',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderTab(
    ColorScheme scheme,
    TextTheme text,
    IconData icon,
    String title,
    String subtitle,
    GameStore store,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeroSummaryCard(scheme, text, store),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(icon, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(title, style: text.titleMedium)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(subtitle, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab(ColorScheme scheme, TextTheme text, GameStore store) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeroSummaryCard(scheme, text, store),
          const SizedBox(height: 16),
          CloudSyncCard(
            session: store.session,
            onLogin: store.login,
            onRegister: store.register,
            onBackup: store.backupToCloud,
            onRestore: store.restoreFromCloud,
            onLogout: store.logout,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../widgets/responsive_body.dart';
import '../../widgets/state_view.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: const SafeArea(
        child: ResponsiveBody(
          child: AppEmptyView(
            icon: Icons.settings_outlined,
            message: 'Halaman pengaturan akan segera hadir.',
          ),
        ),
      ),
    );
  }
}

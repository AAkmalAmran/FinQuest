import 'package:flutter/material.dart';

import '../../../widgets/responsive_body.dart';
import '../../../widgets/soft_card.dart';
import 'auth_form_helpers.dart';

class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    required this.appBarTitle,
    required this.headerIcon,
    required this.headline,
    required this.subtitle,
    required this.form,
    this.errorMessage,
    this.switchLabel,
    this.onSwitch,
    super.key,
  });

  final String appBarTitle;
  final IconData headerIcon;
  final String headline;
  final String subtitle;
  final Widget form;
  final String? errorMessage;
  final String? switchLabel;
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool hasSwitch = switchLabel != null && onSwitch != null;

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SingleChildScrollView(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    headerIcon,
                    size: 32,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                headline,
                style: text.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (errorMessage != null) ...<Widget>[
                      AuthErrorBanner(message: errorMessage!),
                      const SizedBox(height: 16),
                    ],
                    form,
                  ],
                ),
              ),
              if (hasSwitch) ...<Widget>[
                const SizedBox(height: 12),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: onSwitch,
                  child: Text(switchLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

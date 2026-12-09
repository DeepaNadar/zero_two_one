import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/mock_auth_repository.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../auth/controllers/auth_controller.dart';
import '../widgets/market_simulation_settings.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  Future<void> _confirmSignOut(
    BuildContext context,
    AuthController auth,
  ) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Sign out?',
      message: 'You can sign back in with your MPIN or password.',
      confirmLabel: 'Sign out',
    );
    if (confirmed && context.mounted) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Profile and settings',
    body: GetBuilder<AuthController>(
      builder: (auth) => ListView(
        children: [
          const ListTile(
            tileColor: AppColors.surface,
            leading: Icon(Icons.account_circle_outlined),
            title: Text(MockAuthRepository.username),
            subtitle: Text('Demo account · Simulated trades only'),
          ),
          const Divider(),
          ListTile(
            tileColor: AppColors.surface,
            leading: const Icon(
              Icons.logout_outlined,
              color: AppColors.negative,
            ),
            title: const Text(
              'Sign out',
              style: TextStyle(color: AppColors.negative),
            ),
            enabled: !auth.busy,
            onTap: () => _confirmSignOut(context, auth),
          ),
          const Divider(),
          if (auth.error case final error?)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: const TextStyle(color: AppColors.negative),
                ),
              ),
            ),
          const MarketSimulationSettings(),
        ],
      ),
    ),
  );
}

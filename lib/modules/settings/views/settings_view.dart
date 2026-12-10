import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/repositories/mock_auth_repository.dart';
import '../../../data/repositories/trading_repository.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../stores/portfolio/portfolio_store.dart';
import '../../auth/controllers/auth_controller.dart';
import '../widgets/market_simulation_settings.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _resetting = false;

  Future<void> _confirmSignOut(AuthController auth) async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Sign out?',
      message: 'You can sign back in with your MPIN or password.',
      confirmLabel: 'Sign out',
    );
    if (confirmed && mounted) await auth.signOut();
  }

  Future<void> _confirmReset() async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Reset demo trading data?',
      message:
          'This restores the starting wallet balance and clears holdings and executed orders.',
      confirmLabel: 'Reset trading data',
    );
    if (!confirmed || !mounted || _resetting) return;

    setState(() => _resetting = true);
    try {
      await Get.find<TradingRepository>().resetDemo();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo trading data reset')),
        );
      }
    } on AppException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _resetting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: 'Profile',
    toolbarHeight: AppSpacing.tapTarget,
    showHeaderDivider: false,
    backgroundColor: AppColors.surface,
    body: GetBuilder<AuthController>(
      builder: (auth) => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MockAuthRepository.username,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${AppConstants.name} demo account · Simulated trades only',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SettingsSection('Account'),
            Observer(
              builder: (context) => SettingsMetric(
                label: 'Available wallet balance',
                value: switch (Get.find<PortfolioStore>().walletBalancePaise) {
                  final int balance => IndianFormatters.currency(balance),
                  null => '—',
                },
              ),
            ),
            const MarketSimulationSettings(),
            const SettingsSection('Data'),
            ListTile(
              dense: true,
              minTileHeight: AppSpacing.tapTarget,
              textColor: AppColors.negative,
              iconColor: AppColors.negative,
              title: Text(
                _resetting
                    ? 'Resetting demo trading data…'
                    : 'Reset demo trading data',
              ),
              trailing: const Icon(Icons.restart_alt),
              enabled: !_resetting,
              onTap: _confirmReset,
            ),
            const Divider(),
            ListTile(
              dense: true,
              minTileHeight: AppSpacing.tapTarget,
              title: const Text('Sign out'),
              trailing: const Icon(Icons.logout_outlined, size: 20),
              enabled: !auth.busy && !_resetting,
              onTap: () => _confirmSignOut(auth),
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
          ],
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../data/repositories/trading_repository.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';

class HoldingsView extends StatelessWidget {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<TradingRepository>();
    return Observer(
      builder: (context) {
        final snapshot = repository.state;
        if (snapshot == null) {
          final error = repository.initializationError;
          if (error == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return DashboardPanel(
            storageKey: 'holdings-unavailable',
            child: AppEmptyState(
              icon: Icons.error_outline,
              title: 'Holdings unavailable',
              message: error,
            ),
          );
        }
        final holdings = snapshot.holdings.values.toList();
        if (holdings.isEmpty) {
          return const DashboardPanel(
            storageKey: 'holdings-empty',
            child: AppEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No holdings',
              message: 'Stocks you buy will appear here.',
            ),
          );
        }
        return ListView.separated(
          key: const PageStorageKey('holdings'),
          itemCount: holdings.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final holding = holdings[index];
            return ListTile(
              key: ValueKey(holding.symbol),
              tileColor: AppColors.surface,
              title: Text(holding.symbol),
              subtitle: Text(
                '${holding.quantity} shares · Avg ${IndianFormatters.currency(holding.averagePurchasePricePaise)}',
                style: AppTypography.financial,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed<void>(
                AppRoutes.orderTicket,
                arguments: holding.symbol,
              ),
            );
          },
        );
      },
    );
  }
}

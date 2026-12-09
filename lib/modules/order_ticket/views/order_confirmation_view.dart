import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../controllers/order_ticket_controller.dart';
import '../widgets/order_execution_summary.dart';

class OrderConfirmationView extends StatelessWidget {
  const OrderConfirmationView({super.key});

  void _viewHoldings() {
    Get.find<DashboardController>().showHoldings();
    Get.until((route) => route.settings.name == AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final receipt = Get.arguments;
    return AppScaffold(
      title: 'Order confirmation',
      body: receipt is! OrderReceipt
          ? const Center(child: Text('Order confirmation unavailable.'))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                OrderExecutionSummary(
                  order: receipt.order,
                  balancePaise: receipt.balancePaise,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'View holdings', onPressed: _viewHoldings),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => Get.toNamed<void>(
                    AppRoutes.orderDetails,
                    arguments: receipt.order.id,
                  ),
                  child: const Text('View order details'),
                ),
              ],
            ),
    );
  }
}

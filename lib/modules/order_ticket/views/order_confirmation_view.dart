import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_action_bar.dart';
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
      body: receipt is! OrderReceipt
          ? const Center(child: Text('Order confirmation unavailable.'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    children: [
                      OrderExecutionSummary(
                        order: receipt.order,
                        balancePaise: receipt.balancePaise,
                      ),
                    ],
                  ),
                ),
                AppActionBar(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sectionInset,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppButton(
                        label: 'View holdings',
                        onPressed: _viewHoldings,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: () => Get.toNamed<void>(
                          AppRoutes.orderDetails,
                          arguments: receipt.order.id,
                        ),
                        child: const Text('View order details'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

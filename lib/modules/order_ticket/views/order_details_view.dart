import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/trading_repository.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../widgets/order_execution_summary.dart';

class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments;
    final repository = Get.find<TradingRepository>();
    return AppScaffold(
      title: 'Order details',
      showHeaderDivider: false,
      toolbarHeight: AppSpacing.tapTarget,
      backgroundColor: AppColors.surface,
      body: Observer(
        builder: (context) {
          final order = repository.state?.orders.firstWhereOrNull(
            (order) => order.id == id,
          );
          return order == null
              ? const Center(child: Text('Order unavailable.'))
              : ListView(children: [OrderExecutionSummary(order: order)]);
        },
      ),
    );
  }
}

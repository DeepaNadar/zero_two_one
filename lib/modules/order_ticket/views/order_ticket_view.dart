import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/mock_api_service.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/dashboard_panel.dart';

class OrderTicketView extends StatelessWidget {
  const OrderTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final symbol = Get.arguments;
    final supported =
        symbol is String && MockApiService.symbols.contains(symbol);
    return AppScaffold(
      title: 'Order ticket',
      body: DashboardPanel(
        storageKey: 'order-ticket',
        child: AppEmptyState(
          icon: Icons.receipt_long_outlined,
          title: supported ? symbol : 'Stock unavailable',
          message: supported
              ? 'Order placement will be available in a later phase.'
              : 'Return to Market and select a supported stock.',
        ),
      ),
    );
  }
}

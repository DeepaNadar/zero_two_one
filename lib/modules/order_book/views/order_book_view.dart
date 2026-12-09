import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/underline_tab_bar.dart';
import 'executed_orders_view.dart';

class OrderBookView extends StatelessWidget {
  const OrderBookView({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Column(
      children: [
        UnderlineTabBar(labels: ['Pending', 'Executed']),
        Expanded(
          child: TabBarView(
            children: [
              DashboardPanel(
                storageKey: 'pending',
                child: AppEmptyState(
                  icon: Icons.pending_actions_outlined,
                  title: 'No pending orders',
                  message: 'Market orders execute immediately.',
                ),
              ),
              ExecutedOrdersView(),
            ],
          ),
        ),
      ],
    ),
  );
}

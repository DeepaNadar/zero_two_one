import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../order_book/views/order_book_view.dart';
import '../../portfolio/views/portfolio_view.dart';
import '../../watchlist/views/watchlist_view.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_navigation_bar.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<DashboardController>(
    builder: (dashboard) => AppScaffold(
      title: AppConstants.name,
      actions: [
        IconButton(
          tooltip: 'Profile and settings',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => Get.toNamed<void>(AppRoutes.settings),
        ),
      ],
      body: IndexedStack(
        index: dashboard.selected.index,
        children: const [
          WatchlistView(),
          DashboardPanel(
            storageKey: 'market',
            child: AppEmptyState(
              icon: Icons.show_chart,
              title: 'Market quotes',
              message: 'Live quotes will appear here.',
            ),
          ),
          PortfolioView(),
          OrderBookView(),
        ],
      ),
      bottomNavigationBar: DashboardNavigationBar(
        selected: dashboard.selected,
        onSelected: dashboard.select,
      ),
    ),
  );
}

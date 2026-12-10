import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../market/views/market_view.dart';
import '../../order_book/views/executed_orders_view.dart';
import '../../portfolio/views/holdings_view.dart';
import '../../watchlist/views/watchlist_view.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_navigation_bar.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<DashboardController>(
    builder: (dashboard) => AppScaffold(
      toolbarHeight: AppSpacing.tapTarget,
      showHeaderDivider: false,
      backgroundColor: dashboard.selected == DashboardDestination.market
          ? null
          : AppColors.surface,
      title: switch (dashboard.selected) {
        DashboardDestination.watchlist => 'Watchlist',
        DashboardDestination.market => 'Market',
        DashboardDestination.holdings => 'Holdings',
        DashboardDestination.orders => 'Order Book',
      },
      actions: [
        IconButton(
          tooltip: 'Profile and settings',
          icon: const AppIcon(AppGlyph.profile, size: 20),
          onPressed: () => Get.toNamed<void>(AppRoutes.settings),
        ),
      ],
      body: IndexedStack(
        index: dashboard.selected.index,
        children: [
          TickerMode(
            enabled: dashboard.selected == DashboardDestination.watchlist,
            child: const WatchlistView(),
          ),
          TickerMode(
            enabled: dashboard.selected == DashboardDestination.market,
            child: const MarketView(),
          ),
          TickerMode(
            enabled: dashboard.selected == DashboardDestination.holdings,
            child: const HoldingsView(),
          ),
          const ExecutedOrdersView(),
        ],
      ),
      bottomNavigationBar: DashboardNavigationBar(
        selected: dashboard.selected,
        onSelected: dashboard.select,
      ),
    ),
  );
}

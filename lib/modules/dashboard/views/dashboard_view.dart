import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../market/views/market_view.dart';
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
      title: switch (dashboard.selected) {
        DashboardDestination.watchlist => 'Watchlist',
        DashboardDestination.market => 'Market',
        DashboardDestination.portfolio => 'Portfolio',
        DashboardDestination.orders => 'Orders',
      },
      actions: [
        IconButton(
          tooltip: 'Profile and settings',
          icon: const Icon(Icons.account_circle_outlined),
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
            enabled: dashboard.selected == DashboardDestination.portfolio,
            child: PortfolioView(holdingsRequests: dashboard.holdingsRequests),
          ),
          const OrderBookView(),
        ],
      ),
      bottomNavigationBar: DashboardNavigationBar(
        selected: dashboard.selected,
        onSelected: dashboard.select,
      ),
    ),
  );
}

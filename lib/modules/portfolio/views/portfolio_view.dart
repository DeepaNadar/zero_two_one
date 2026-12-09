import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/underline_tab_bar.dart';
import 'holdings_view.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key, this.holdingsRequests = 0});

  final int holdingsRequests;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    key: ValueKey(holdingsRequests),
    length: 2,
    initialIndex: holdingsRequests == 0 ? 0 : 1,
    child: const Column(
      children: [
        UnderlineTabBar(labels: ['Portfolio', 'Holdings']),
        Expanded(
          child: TabBarView(
            children: [
              DashboardPanel(
                storageKey: 'portfolio',
                child: AppEmptyState(
                  icon: Icons.pie_chart_outline,
                  title: 'Portfolio summary',
                  message: 'Your invested value and P&L will appear here.',
                ),
              ),
              HoldingsView(),
            ],
          ),
        ),
      ],
    ),
  );
}

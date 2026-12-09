import 'package:flutter/material.dart';

import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/underline_tab_bar.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Column(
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
              DashboardPanel(
                storageKey: 'holdings',
                child: AppEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No holdings',
                  message: 'Stocks you buy will appear here.',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

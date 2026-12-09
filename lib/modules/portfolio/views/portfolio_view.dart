import 'package:flutter/material.dart';

import '../../../shared/widgets/underline_tab_bar.dart';
import 'holdings_view.dart';
import 'portfolio_overview.dart';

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
          child: TabBarView(children: [PortfolioOverview(), HoldingsView()]),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/dashboard_controller.dart';

class DashboardNavigationBar extends StatelessWidget {
  const DashboardNavigationBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DashboardDestination selected;
  final ValueChanged<DashboardDestination> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.divider)),
    ),
    child: Padding(
      padding: const EdgeInsets.only(top: 1),
      child: NavigationBar(
        selectedIndex: selected.index,
        onDestinationSelected: (index) =>
            onSelected(DashboardDestination.values[index]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            label: 'Watchlist',
          ),
          NavigationDestination(icon: Icon(Icons.trending_up), label: 'Market'),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            label: 'Portfolio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
        ],
      ),
    ),
  );
}

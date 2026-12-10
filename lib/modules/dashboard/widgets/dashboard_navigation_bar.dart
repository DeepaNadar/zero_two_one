import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_icon.dart';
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
            icon: AppIcon(AppGlyph.watchlist),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: AppIcon(AppGlyph.market),
            label: 'Market',
          ),
          NavigationDestination(
            icon: AppIcon(AppGlyph.portfolio),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: AppIcon(AppGlyph.orders),
            label: 'Orders',
          ),
        ],
      ),
    ),
  );
}

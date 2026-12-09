import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/underline_tab_bar.dart';

class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  static const _labels = [
    'Watchlist 1',
    'Watchlist 2',
    'Watchlist 3',
    'Watchlist 4',
  ];

  static void _showEntry(BuildContext context, String title, String message) {
    AppBottomSheet.show(context, title: title, child: Text(message));
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _labels.length,
    child: const _WatchlistContent(),
  );
}

class _WatchlistContent extends StatelessWidget {
  const _WatchlistContent();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Material(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.search),
                  label: const Text(
                    'Search or add scrips',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => WatchlistView._showEntry(
                    context,
                    'Search or add scrips',
                    'Scrip search will be available when watchlist management is added.',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: 'Edit active watchlist',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  final index = DefaultTabController.of(context).index;
                  WatchlistView._showEntry(
                    context,
                    'Edit ${WatchlistView._labels[index]}',
                    'Editing will be available when watchlist management is added.',
                  );
                },
              ),
              IconButton(
                tooltip: 'Manage all watchlists',
                icon: const Icon(Icons.playlist_add_check_outlined),
                onPressed: () => WatchlistView._showEntry(
                  context,
                  'Manage watchlists',
                  'Creating, renaming, and reordering watchlists will be available in a later phase.',
                ),
              ),
            ],
          ),
        ),
      ),
      const UnderlineTabBar(labels: WatchlistView._labels, scrollable: true),
      Expanded(
        child: TabBarView(
          children: [
            for (final label in WatchlistView._labels)
              DashboardPanel(
                storageKey: label,
                child: const AppEmptyState(
                  icon: Icons.bookmark_border,
                  title: 'No scrips yet',
                  message: 'Stocks you add will appear here.',
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

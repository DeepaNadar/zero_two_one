import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/watchlist.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/keyed_stock_list.dart';
import '../../../shared/widgets/stock_quote_row.dart';
import '../../market/controllers/market_controller.dart';
import '../../market/widgets/market_catalog_empty.dart';
import '../controllers/watchlist_controller.dart';
import 'stock_picker_view.dart';

class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  Future<void> _addScrips(
    BuildContext context,
    WatchlistController controller,
    Watchlist list,
  ) async {
    final symbols = await StockPickerView.pick(list.symbols);
    if (symbols == null || symbols.isEmpty || !context.mounted) return;
    try {
      await controller.addSymbols(list.id, symbols);
    } on AppException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => GetBuilder<WatchlistController>(
    builder: (controller) {
      final active = controller.active;
      if (controller.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error case final error?) {
        return DashboardPanel(
          storageKey: 'watchlist-load-error',
          child: AppEmptyState(
            icon: Icons.error_outline,
            title: 'Watchlists unavailable',
            message: error,
            action: TextButton(
              onPressed: controller.load,
              child: const Text('Retry'),
            ),
          ),
        );
      }

      return Column(
        children: [
          _WatchlistTabs(controller: controller),
          if (active != null)
            ColoredBox(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                      ),
                      icon: const Icon(Icons.search),
                      label: const Text('Search and add scrips'),
                      onPressed: () => _addScrips(context, controller, active),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${active.symbols.length} ${active.symbols.length == 1 ? 'scrip' : 'scrips'}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => Get.toNamed<void>(
                            AppRoutes.editWatchlist,
                            arguments: active.id,
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const Divider(),
          Expanded(
            child: switch (active) {
              null => DashboardPanel(
                storageKey: 'no-watchlists',
                child: AppEmptyState(
                  icon: Icons.bookmark_border,
                  title: 'No watchlists',
                  message: 'Create a watchlist to follow your scrips.',
                  action: TextButton(
                    onPressed: () =>
                        Get.toNamed<void>(AppRoutes.manageWatchlists),
                    child: const Text('Create watchlist'),
                  ),
                ),
              ),
              Watchlist(symbols: final symbols) when symbols.isEmpty =>
                DashboardPanel(
                  storageKey: active.id,
                  child: AppEmptyState(
                    icon: Icons.bookmark_border,
                    title: 'No scrips yet',
                    message: 'Add scrips to see their live prices here.',
                    action: TextButton(
                      onPressed: () => _addScrips(context, controller, active),
                      child: const Text('Add scrips'),
                    ),
                  ),
                ),
              Watchlist() => _WatchlistQuotes(list: active),
            },
          ),
        ],
      );
    },
  );
}

class _WatchlistTabs extends StatelessWidget {
  const _WatchlistTabs({required this.controller});

  final WatchlistController controller;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                for (final list in controller.lists)
                  _WatchlistTab(
                    key: ValueKey(list.id),
                    list: list,
                    selected: list.id == controller.active?.id,
                    onTap: () => controller.select(list.id),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24, child: VerticalDivider(width: 1)),
        Tooltip(
          message: 'Manage watchlists',
          child: TextButton.icon(
            icon: const Icon(Icons.playlist_add_check_outlined, size: 18),
            label: const Text('Manage'),
            onPressed: () => Get.toNamed<void>(AppRoutes.manageWatchlists),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    ),
  );
}

class _WatchlistTab extends StatelessWidget {
  const _WatchlistTab({
    super.key,
    required this.list,
    required this.selected,
    required this.onTap,
  });

  final Watchlist list;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: () {
        onTap();
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 150),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48, maxWidth: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: selected ? AppColors.accent : Colors.transparent,
            ),
          ),
        ),
        child: Text(
          list.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? AppColors.accent : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

class _WatchlistQuotes extends StatelessWidget {
  const _WatchlistQuotes({required this.list});

  final Watchlist list;

  @override
  Widget build(BuildContext context) => GetBuilder<MarketController>(
    id: MarketController.catalog,
    builder: (market) {
      final quotes = market.repository.store.quotes;
      if (quotes.isEmpty) {
        return MarketCatalogEmpty(repository: market.repository);
      }
      return KeyedStockList(
        key: PageStorageKey('watchlist-${list.id}'),
        quotes: list.symbols.map((symbol) => quotes[symbol]!).toList(),
        rowBuilder: (context, quote, key) => StockQuoteRow(
          key: key,
          quote: quote,
          subtitle: quote.stock.exchange,
          onTap: () => Get.toNamed<void>(
            AppRoutes.orderTicket,
            arguments: quote.stock.symbol,
          ),
        ),
      );
    },
  );
}

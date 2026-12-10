import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/watchlist.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_icon.dart';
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
                  AppSpacing.sectionInset,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sectionInset,
                        ),
                        side: const BorderSide(color: AppColors.divider),
                        foregroundColor: AppColors.textSecondary,
                        backgroundColor: AppColors.background,
                        textStyle: AppTypography.quotePrice.copyWith(
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      icon: const AppIcon(AppGlyph.search, size: 18),
                      label: const Text('Search and add scrips'),
                      onPressed: () => _addScrips(context, controller, active),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${active.symbols.length} ${active.symbols.length == 1 ? 'scrip' : 'scrips'}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0,
                                ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => Get.toNamed<void>(
                            AppRoutes.editWatchlist,
                            arguments: active.id,
                          ),
                          style: TextButton.styleFrom(
                            textStyle: AppTypography.action,
                            minimumSize: const Size.square(
                              AppSpacing.tapTarget,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                          ),
                          icon: const AppIcon(AppGlyph.edit, size: 14),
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
                    message:
                        'Search by symbol or company name to add stocks and track their live prices.',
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
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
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
            const SizedBox(
              height: AppSpacing.tapTarget,
              child: VerticalDivider(width: 1),
            ),
            SizedBox.square(
              dimension: AppSpacing.tapTarget,
              child: IconButton(
                tooltip: 'Manage watchlists',
                icon: const AppIcon(
                  AppGlyph.sliders,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => Get.toNamed<void>(AppRoutes.manageWatchlists),
              ),
            ),
          ],
        ),
        const Divider(),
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
        constraints: const BoxConstraints(
          minHeight: AppSpacing.tapTarget,
          maxWidth: 200,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: selected ? AppColors.accent : Colors.transparent,
            ),
          ),
        ),
        child: Align(
          widthFactor: 1,
          alignment: Alignment.center,
          child: Text(
            list.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? AppColors.accent : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
            ),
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
          watchlistStyle: true,
          showTickGradient: true,
          onTap: () => Get.toNamed<void>(
            AppRoutes.orderTicket,
            arguments: quote.stock.symbol,
          ),
        ),
      );
    },
  );
}

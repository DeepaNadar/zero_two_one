import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bottom_sheet.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/keyed_stock_list.dart';
import '../../../shared/widgets/quote_list_header.dart';
import '../../../shared/widgets/stock_quote_row.dart';
import '../../../stores/market/market_store.dart';
import '../../watchlist/controllers/watchlist_controller.dart';
import '../../watchlist/widgets/watchlist_name_dialog.dart';
import '../controllers/market_controller.dart';
import '../widgets/market_catalog_empty.dart';

class MarketView extends StatelessWidget {
  const MarketView({super.key});

  Future<void> _addToWatchlist(BuildContext context, String symbol) async {
    FocusScope.of(context).unfocus();
    final watchlists = Get.find<WatchlistController>();
    if (watchlists.loading || watchlists.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Open Watchlist to finish loading your watchlists.'),
        ),
      );
      return;
    }
    final target = await AppBottomSheet.show<({String? id})>(
      context,
      title: 'Add $symbol to watchlist',
      child: Builder(
        builder: (sheetContext) => Column(
          children: [
            for (final list in watchlists.lists)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  list.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: list.symbols.contains(symbol)
                    ? const Text('Already added')
                    : const Icon(Icons.add),
                enabled: !list.symbols.contains(symbol),
                onTap: () => Navigator.of(sheetContext).pop((id: list.id)),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.playlist_add),
              title: const Text('Create watchlist'),
              onTap: () => Navigator.of(sheetContext).pop((id: null)),
            ),
          ],
        ),
      ),
    );
    if (target == null || !context.mounted) return;
    try {
      if (target.id case final id?) {
        await watchlists.addSymbols(id, [symbol]);
      } else {
        final name = await showWatchlistNameDialog(context);
        if (name == null || !context.mounted) return;
        await watchlists.createWithSymbol(name, symbol);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$symbol added to watchlist.')));
      }
    } on AppException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => GetBuilder<MarketController>(
    id: MarketController.catalog,
    builder: (market) {
      final store = market.repository.store;
      final running = store.status == MarketStatus.running;
      final status = switch (store.status) {
        MarketStatus.running => 'Live simulation',
        MarketStatus.paused => 'Simulation paused',
        MarketStatus.failed ||
        MarketStatus.disposed => 'Simulation unavailable',
        _ => 'Starting simulation',
      };
      return Column(
        children: [
          ColoredBox(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: running
                            ? AppColors.positive
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          status,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    onChanged: market.setQuery,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search symbol or company',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: store.quotes.isEmpty
                ? MarketCatalogEmpty(repository: market.repository)
                : GetBuilder<MarketController>(
                    id: MarketController.search,
                    builder: (market) {
                      final quotes = market.matches.toList();
                      if (quotes.isEmpty) {
                        return const DashboardPanel(
                          storageKey: 'market-no-results',
                          child: AppEmptyState(
                            icon: Icons.search_off,
                            title: 'No matching stocks',
                            message: 'Try another company name or symbol.',
                          ),
                        );
                      }
                      return KeyedStockList(
                        key: const PageStorageKey('market-stocks'),
                        header: const QuoteListHeader(
                          trailingWidth: AppSpacing.tapTarget,
                        ),
                        quotes: quotes,
                        rowBuilder: (context, quote, key) => StockQuoteRow(
                          key: key,
                          quote: quote,
                          subtitle: quote.stock.exchange,
                          watchlistStyle: true,
                          showTickGradient: true,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            Get.toNamed<void>(
                              AppRoutes.orderTicket,
                              arguments: quote.stock.symbol,
                            );
                          },
                          trailing: GetBuilder<WatchlistController>(
                            builder: (watchlists) {
                              final symbol = quote.stock.symbol;
                              final added = watchlists.lists.any(
                                (list) => list.symbols.contains(symbol),
                              );
                              return IconButton(
                                tooltip: 'Add $symbol to watchlist',
                                isSelected: added,
                                icon: const Icon(Icons.bookmark_border_rounded),
                                selectedIcon: const Icon(
                                  Icons.bookmark_rounded,
                                  color: AppColors.accent,
                                ),
                                onPressed: () =>
                                    _addToWatchlist(context, symbol),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );
}

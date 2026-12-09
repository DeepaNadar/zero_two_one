import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/keyed_stock_list.dart';
import '../../../shared/widgets/stock_quote_row.dart';
import '../../market/controllers/market_controller.dart';
import '../../market/widgets/market_catalog_empty.dart';
import '../controllers/stock_picker_controller.dart';

class StockPickerView extends StatelessWidget {
  const StockPickerView({super.key});

  static Future<List<String>?> pick(Iterable<String> existing) async {
    final result = await Get.toNamed<dynamic>(
      AppRoutes.stockPicker,
      arguments: existing,
    );
    return result is List<String> ? result : null;
  }

  @override
  Widget build(BuildContext context) => GetBuilder<StockPickerController>(
    builder: (picker) => AppScaffold(
      title: 'Add scrips',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              onChanged: picker.setQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search symbol or company',
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: GetBuilder<MarketController>(
              id: MarketController.catalog,
              builder: (market) {
                final quotes = market.repository.store.quotes;
                if (quotes.isEmpty) {
                  return MarketCatalogEmpty(repository: market.repository);
                }
                final matches = matchingQuotes(
                  quotes.values,
                  picker.query,
                ).toList();
                if (matches.isEmpty) {
                  return const DashboardPanel(
                    storageKey: 'picker-no-results',
                    child: AppEmptyState(
                      icon: Icons.search_off,
                      title: 'No matching stocks',
                      message: 'Try another company name or symbol.',
                    ),
                  );
                }
                return KeyedStockList(
                  quotes: matches,
                  rowBuilder: (context, quote, key) {
                    final symbol = quote.stock.symbol;
                    final alreadyAdded = picker.existing.contains(symbol);
                    return StockQuoteRow(
                      key: key,
                      quote: quote,
                      subtitle: quote.stock.companyName,
                      onTap: alreadyAdded ? null : () => picker.toggle(symbol),
                      trailing: alreadyAdded
                          ? Semantics(
                              label: '$symbol already added',
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.sm,
                                ),
                                child: Text(
                                  'Added',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                            )
                          : Tooltip(
                              message: 'Select $symbol',
                              child: Checkbox(
                                value: picker.isSelected(symbol),
                                onChanged: (_) => picker.toggle(symbol),
                              ),
                            ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(),
          ColoredBox(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Flexible(child: Text('${picker.selected.length} selected')),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Add selected scrips',
                      onPressed: picker.selected.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(picker.selected),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

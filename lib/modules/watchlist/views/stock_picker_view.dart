import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/indian_formatters.dart';
import '../../../shared/widgets/app_action_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/dashboard_panel.dart';
import '../../../shared/widgets/keyed_stock_list.dart';
import '../../../shared/widgets/quote_observer.dart';
import '../../../stores/market/stock_quote_store.dart';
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
      toolbarHeight: AppSpacing.tapTarget,
      showHeaderDivider: false,
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sectionInset,
            ),
            child: TextField(
              onChanged: picker.setQuery,
              textInputAction: TextInputAction.search,
              style: AppTypography.quotePrice.copyWith(
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                prefixIcon: const Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AppIcon(
                    AppGlyph.search,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 44,
                ),
                hintText: 'Search company or symbol',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                isDense: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sectionInset,
                  vertical: AppSpacing.sm,
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                ),
              ),
            ),
          ),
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
                    return _PickerRow(
                      key: key,
                      quote: quote,
                      alreadyAdded: alreadyAdded,
                      selected: picker.isSelected(symbol),
                      onTap: alreadyAdded ? null : () => picker.toggle(symbol),
                    );
                  },
                );
              },
            ),
          ),
          AppActionBar(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sectionInset,
            ),
            child: AppButton(
              label: switch (picker.selected.length) {
                0 => 'Select scrips to add',
                1 => 'Add 1 selected scrip',
                final count => 'Add $count selected scrips',
              },
              onPressed: picker.selected.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(picker.selected),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    super.key,
    required this.quote,
    required this.alreadyAdded,
    required this.selected,
    required this.onTap,
  });

  final StockQuoteStore quote;
  final bool alreadyAdded;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final stock = quote.stock;
    final secondary = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final foreground = alreadyAdded
        ? AppColors.textSecondary
        : AppColors.textPrimary;
    return Column(
      children: [
        Semantics(
          checked: alreadyAdded || selected,
          enabled: !alreadyAdded,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.quoteRowHeight - 1,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Tooltip(
                      message: alreadyAdded
                          ? '${stock.symbol} already added'
                          : 'Select ${stock.symbol}',
                      excludeFromSemantics: true,
                      child: ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.sectionInset,
                          ),
                          child: SizedBox.square(
                            dimension: 20,
                            child: IgnorePointer(
                              child: Checkbox(
                                value: alreadyAdded || selected,
                                onChanged: onTap == null
                                    ? null
                                    : (_) => onTap!(),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.xs,
                                  ),
                                ),
                                side: const BorderSide(
                                  color: AppColors.inputBorder,
                                  width: 1.5,
                                ),
                                fillColor: WidgetStateProperty.resolveWith((
                                  states,
                                ) {
                                  if (states.contains(WidgetState.disabled)) {
                                    return AppColors.disabledFill;
                                  }
                                  if (states.contains(WidgetState.selected)) {
                                    return AppColors.accent;
                                  }
                                  return Colors.transparent;
                                }),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  stock.symbol,
                                  style: AppTypography.quoteSymbol.copyWith(
                                    color: foreground,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(stock.exchange, style: secondary),
                            ],
                          ),
                          Text(
                            stock.companyName,
                            style: secondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sectionInset),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        QuoteObserver(
                          builder: (context) => Text(
                            IndianFormatters.currency(
                              quote.ltpPaise,
                              showCurrencySymbol: false,
                            ),
                            style: AppTypography.quotePrice
                                .merge(AppTypography.financial)
                                .copyWith(color: foreground),
                            textAlign: TextAlign.end,
                          ),
                        ),
                        if (alreadyAdded)
                          Text('Already added', style: secondary),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

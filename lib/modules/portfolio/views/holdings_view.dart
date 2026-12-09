import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get/get.dart';
import 'package:mobx/mobx.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/quote_observer.dart';
import '../../../stores/portfolio/portfolio_store.dart';
import '../widgets/holding_row.dart';
import '../widgets/portfolio_totals.dart';

class HoldingsView extends StatelessWidget {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolio = Get.find<PortfolioStore>();
    return CustomScrollView(
      key: const PageStorageKey('holdings'),
      slivers: [
        SliverToBoxAdapter(
          child: PortfolioTotals(portfolio: portfolio, compact: true),
        ),
        const SliverToBoxAdapter(child: Divider()),
        SliverToBoxAdapter(child: _SortControl(portfolio: portfolio)),
        _HoldingList(portfolio: portfolio),
      ],
    );
  }
}

class _SortControl extends StatelessWidget {
  const _SortControl({required this.portfolio});

  final PortfolioStore portfolio;

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) => ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            const Text('Sort by'),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: DropdownButton<HoldingsSort>(
                value: portfolio.sort,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                onChanged: (sort) {
                  if (sort != null) portfolio.selectSort(sort);
                },
                items: [
                  for (final sort in HoldingsSort.values)
                    DropdownMenuItem(
                      value: sort,
                      child: Text(sort.label, overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HoldingList extends StatelessWidget {
  const _HoldingList({required this.portfolio});

  final PortfolioStore portfolio;

  @override
  Widget build(BuildContext context) => QuoteObserver(
    builder: (context) {
      final symbols = portfolio.sortedSymbols;
      if (symbols.isEmpty) return _emptyState();
      final rows = untracked(
        () => [for (final symbol in symbols) portfolio.holdings[symbol]!],
      );
      final indices = {
        for (final (index, symbol) in symbols.indexed) symbol: index,
      };
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final symbol = symbols[index];
            return HoldingRow(key: ValueKey(symbol), holding: rows[index]);
          },
          childCount: symbols.length,
          findChildIndexCallback: (key) =>
              key is ValueKey<String> ? indices[key.value] : null,
        ),
      );
    },
  );

  Widget _emptyState() {
    final balance = portfolio.walletBalancePaise;
    final error = portfolio.initializationError;
    final hasPositions = portfolio.holdingsCount > 0;
    final Widget state;
    if (balance == null && error == null) {
      state = const Center(child: CircularProgressIndicator());
    } else {
      state = AppEmptyState(
        icon: error != null || hasPositions
            ? Icons.error_outline
            : Icons.inventory_2_outlined,
        title: error != null
            ? 'Holdings unavailable'
            : hasPositions
            ? 'Quotes unavailable'
            : 'No holdings',
        message:
            error ??
            (hasPositions
                ? 'Your positions will appear when market quotes are available.'
                : 'Stocks you buy will appear here.'),
      );
    }
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: state,
      ),
    );
  }
}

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
        SliverToBoxAdapter(child: PortfolioTotals(portfolio: portfolio)),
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

  Future<void> _showSort(BuildContext context, HoldingsSort current) async {
    final selected = await showModalBottomSheet<HoldingsSort>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (context) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'Sort holdings by',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final option in HoldingsSort.values) ...[
                ListTile(
                  selected: option == current,
                  selectedColor: AppColors.accent,
                  minTileHeight: 52,
                  title: Text(option.label),
                  trailing: option == current
                      ? const Icon(Icons.check, size: 18)
                      : null,
                  onTap: () => Navigator.pop(context, option),
                ),
                const Divider(),
              ],
            ],
          ),
        ),
      ),
    );
    if (selected != null && context.mounted) portfolio.selectSort(selected);
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final current = portfolio.sort;
      final sortLabel = switch (current) {
        HoldingsSort.pnlDescending || HoldingsSort.pnlAscending => 'P&L',
        HoldingsSort.symbolAscending ||
        HoldingsSort.symbolDescending => 'Symbol',
        _ => 'Current value',
      };
      final count = portfolio.holdingsCount;
      return Column(
        children: [
          ColoredBox(
            color: AppColors.background,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '$count ${count == 1 ? 'holding' : 'holdings'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryOnBackground,
                      ),
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    child: TextButton.icon(
                      onPressed: () => _showSort(context, current),
                      icon: const Icon(Icons.swap_vert, size: 16),
                      label: Text('Sort: $sortLabel', textAlign: TextAlign.end),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, AppSpacing.tapTarget),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
        ],
      );
    },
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

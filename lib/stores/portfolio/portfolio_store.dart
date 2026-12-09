import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';

import '../../data/models/holding.dart';
import '../../data/repositories/trading_repository.dart';
import '../market/market_store.dart';
import '../market/stock_quote_store.dart';
import 'holding_store.dart';

enum HoldingsSort {
  pnlDescending('P&L high to low'),
  pnlAscending('P&L low to high'),
  symbolAscending('Symbol A to Z'),
  symbolDescending('Symbol Z to A'),
  valueAscending('Value low to high'),
  valueDescending('Value high to low');

  const HoldingsSort(this.label);

  final String label;
}

final class PortfolioStore {
  PortfolioStore(this._trading, MarketStore market) {
    _stopSync = reaction(
      (_) => (_trading.state?.holdings, market.quotes),
      (inputs) => _sync(inputs.$1 ?? const {}, inputs.$2),
      fireImmediately: true,
    );
  }

  final TradingRepository _trading;
  final _holdings = Observable<Map<String, HoldingStore>>(const {});
  final _sort = Observable(HoldingsSort.pnlDescending);
  late final ReactionDisposer _stopSync;

  Map<String, HoldingStore> get holdings => _holdings.value;
  HoldingsSort get sort => _sort.value;
  int? get walletBalancePaise => _trading.state?.wallet.balancePaise;
  String? get initializationError => _trading.initializationError;

  late final _holdingsCount = Computed(
    () => _trading.state?.holdings.length ?? 0,
  );
  late final _totalInvested = Computed(
    () =>
        _trading.state?.holdings.values.fold<int>(
          0,
          (total, holding) => total + holding.costBasisPaise,
        ) ??
        0,
  );
  late final _totalCurrentValue = Computed<int?>(
    () => holdings.length == holdingsCount
        ? holdings.values.fold<int>(
            0,
            (total, holding) => total + holding.currentValuePaise,
          )
        : null,
  );
  late final _totalPnl = Computed<int?>(() {
    final currentValue = totalCurrentValuePaise;
    return currentValue == null ? null : currentValue - totalInvestedPaise;
  });
  late final _totalPnlPercent = Computed<double?>(() {
    final pnl = totalUnrealizedPnlPaise;
    if (pnl == null) return null;
    final invested = totalInvestedPaise;
    return invested == 0 ? 0.0 : pnl / invested * 100;
  });

  late final _sortedSymbols = Computed<List<String>>(
    _sortSymbols,
    equals: listEquals,
  );

  int get holdingsCount => _holdingsCount.value;
  int get totalInvestedPaise => _totalInvested.value;
  int? get totalCurrentValuePaise => _totalCurrentValue.value;
  int? get totalUnrealizedPnlPaise => _totalPnl.value;
  double? get totalPnlPercent => _totalPnlPercent.value;
  List<String> get sortedSymbols => _sortedSymbols.value;

  void selectSort(HoldingsSort sort) => runInAction(() => _sort.value = sort);

  List<String> _sortSymbols() {
    final sortBy = sort;
    final symbols = holdings.keys.toList()
      ..sort((left, right) {
        final a = holdings[left]!;
        final b = holdings[right]!;
        final result = switch (sortBy) {
          HoldingsSort.pnlDescending => b.unrealizedPnlPaise.compareTo(
            a.unrealizedPnlPaise,
          ),
          HoldingsSort.pnlAscending => a.unrealizedPnlPaise.compareTo(
            b.unrealizedPnlPaise,
          ),
          HoldingsSort.symbolAscending => left.compareTo(right),
          HoldingsSort.symbolDescending => right.compareTo(left),
          HoldingsSort.valueAscending => a.currentValuePaise.compareTo(
            b.currentValuePaise,
          ),
          HoldingsSort.valueDescending => b.currentValuePaise.compareTo(
            a.currentValuePaise,
          ),
        };
        return result == 0 ? left.compareTo(right) : result;
      });
    return List.unmodifiable(symbols);
  }

  void _sync(
    Map<String, Holding> snapshot,
    Map<String, StockQuoteStore> quotes,
  ) {
    runInAction(() {
      final current = holdings;
      final next = <String, HoldingStore>{};
      for (final holding in snapshot.values) {
        final quote = quotes[holding.symbol];
        if (quote == null) continue;
        final store = current[holding.symbol];
        if (store != null && identical(store.quote, quote)) {
          store.sync(holding);
          next[holding.symbol] = store;
        } else {
          next[holding.symbol] = HoldingStore(holding, quote);
        }
      }
      if (!mapEquals(current, next)) _holdings.value = Map.unmodifiable(next);
    });
  }

  void dispose() => _stopSync();
}

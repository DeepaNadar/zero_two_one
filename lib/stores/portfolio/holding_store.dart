import 'package:mobx/mobx.dart';

import '../../data/models/holding.dart';
import '../market/stock_quote_store.dart';

final class HoldingStore {
  HoldingStore(Holding holding, this.quote) : _holding = Observable(holding) {
    assert(holding.symbol == quote.stock.symbol);
  }

  final Observable<Holding> _holding;
  final StockQuoteStore quote;

  String get symbol => quote.stock.symbol;
  int get quantity => _holding.value.quantity;
  int get costBasisPaise => _holding.value.costBasisPaise;

  late final _averageCost = Computed(
    () => _holding.value.averagePurchasePricePaise,
  );
  late final _currentValue = Computed(() => quote.ltpPaise * quantity);
  late final _unrealizedPnl = Computed(
    () => currentValuePaise - costBasisPaise,
  );
  late final _unrealizedPnlPercent = Computed(
    () => costBasisPaise == 0 ? 0.0 : unrealizedPnlPaise / costBasisPaise * 100,
  );

  int get averageCostPaise => _averageCost.value;
  int get currentValuePaise => _currentValue.value;
  int get unrealizedPnlPaise => _unrealizedPnl.value;
  double get unrealizedPnlPercent => _unrealizedPnlPercent.value;

  void sync(Holding holding) {
    assert(holding.symbol == symbol);
    runInAction(() => _holding.value = holding);
  }
}

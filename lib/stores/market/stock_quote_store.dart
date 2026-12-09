import 'package:mobx/mobx.dart';

import '../../data/models/price_tick.dart';
import '../../data/models/stock.dart';

part 'stock_quote_store.g.dart';

enum TickDirection { up, down, unchanged }

// ignore: library_private_types_in_public_api
class StockQuoteStore = _StockQuoteStore with _$StockQuoteStore;

abstract class _StockQuoteStore with Store {
  _StockQuoteStore(this.stock)
    : _ltpPaise = stock.initialPricePaise,
      _previousTickPaise = stock.initialPricePaise;

  final Stock stock;

  @observable
  int _ltpPaise;

  @observable
  int _previousTickPaise;

  @observable
  int _sequence = 0;

  int get ltpPaise => _ltpPaise;
  int get previousTickPaise => _previousTickPaise;
  int get sequence => _sequence;

  @computed
  int get changePaise => _ltpPaise - stock.previousClosePaise;

  @computed
  double get changePercent => changePaise / stock.previousClosePaise * 100;

  @computed
  TickDirection get tickDirection {
    if (_ltpPaise > _previousTickPaise) return TickDirection.up;
    if (_ltpPaise < _previousTickPaise) return TickDirection.down;
    return TickDirection.unchanged;
  }

  @action
  void applyTick(PriceTick tick) {
    if (tick.symbol != stock.symbol ||
        tick.pricePaise <= 0 ||
        tick.sequence <= _sequence) {
      return;
    }
    _previousTickPaise = _ltpPaise;
    _ltpPaise = tick.pricePaise;
    _sequence = tick.sequence;
  }
}

import 'package:mobx/mobx.dart';

import '../../data/models/price_tick.dart';
import '../../data/models/stock.dart';
import '../../data/services/market_feed/market_feed.dart';
import 'stock_quote_store.dart';

part 'market_store.g.dart';

enum MarketStatus { idle, loading, running, paused, failed, disposed }

// ignore: library_private_types_in_public_api
class MarketStore = _MarketStore with _$MarketStore;

abstract class _MarketStore with Store {
  @observable
  Map<String, StockQuoteStore> _quotes = const {};

  @observable
  MarketStatus _status = MarketStatus.idle;

  @observable
  String? _error;

  @observable
  MarketTickRate _rate = MarketTickRate.normal;

  Map<String, StockQuoteStore> get quotes => _quotes;
  MarketStatus get status => _status;
  String? get error => _error;
  MarketTickRate get rate => _rate;

  @action
  void registerStocks(List<Stock> stocks) {
    if (_quotes.isNotEmpty) return;
    _quotes = Map.unmodifiable({
      for (final stock in stocks) stock.symbol: StockQuoteStore(stock),
    });
  }

  void applyTick(PriceTick tick) => _quotes[tick.symbol]?.applyTick(tick);

  @action
  void setStatus(MarketStatus status, {String? error}) {
    _status = status;
    _error = error;
  }

  @action
  void setRate(MarketTickRate rate) => _rate = rate;
}

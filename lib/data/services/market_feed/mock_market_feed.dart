import 'dart:async';
import 'dart:math';

import '../../models/price_tick.dart';
import '../../models/stock.dart';
import 'market_feed.dart';

final class MockMarketFeed implements MarketFeed {
  MockMarketFeed({Random? random, DateTime Function()? now})
    : _random = random ?? Random(),
      _now = now ?? DateTime.now;

  final Random _random;
  final DateTime Function() _now;
  final _controller = StreamController<PriceTick>.broadcast();
  final _prices = <String, int>{};
  List<String> _symbols = const [];
  MarketTickRate _rate = MarketTickRate.normal;
  Timer? _timer;
  int _nextSymbol = 0;
  int _sequence = 0;

  @override
  Stream<PriceTick> get ticks => _controller.stream;

  @override
  MarketTickRate get rate => _rate;

  @override
  void start(List<Stock> stocks) {
    if (_controller.isClosed || _symbols.isNotEmpty || stocks.isEmpty) return;
    for (final stock in stocks) {
      _prices[stock.symbol] = max(1, stock.initialPricePaise);
    }
    _symbols = _prices.keys.toList(growable: false);
    resume();
  }

  @override
  void setRate(MarketTickRate rate) {
    if (_rate == rate || _controller.isClosed) return;
    _rate = rate;
    if (_timer != null) {
      pause();
      resume();
    }
  }

  @override
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void resume() {
    if (_controller.isClosed || _symbols.isEmpty || _timer != null) return;
    final interval = Duration(
      microseconds:
          Duration.microsecondsPerSecond ~/ _rate.totalFor(_symbols.length),
    );
    _timer = Timer.periodic(interval, (_) => _emitTick());
  }

  void _emitTick() {
    final symbol = _symbols[_nextSymbol];
    _nextSymbol = (_nextSymbol + 1) % _symbols.length;
    final current = _prices[symbol]!;
    // A tick moves at most four basis points, with a one-paise minimum step.
    final maxStep = max(1, current ~/ 2500);
    final step = 1 + _random.nextInt(min(maxStep, 1 << 30));
    final rising = _random.nextBool();
    final candidate = rising ? current + step : current - step;
    final price = rising && candidate < current ? current : max(1, candidate);
    _prices[symbol] = price;
    _controller.add(
      PriceTick(
        symbol: symbol,
        pricePaise: price,
        timestamp: _now(),
        sequence: ++_sequence,
      ),
    );
  }

  @override
  Future<void> dispose() {
    pause();
    return _controller.close();
  }
}

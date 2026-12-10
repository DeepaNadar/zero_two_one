import 'dart:async';
import 'dart:math';

import '../../models/price_tick.dart';
import '../../models/stock.dart';
import 'market_feed.dart';

final class MockMarketFeed implements MarketFeed {
  MockMarketFeed({Random? random, DateTime Function()? now})
    : _random = random ?? Random(),
      _now = now ?? DateTime.now;

  static const _pulsesPerWindow = 20;

  final Random _random;
  final DateTime Function() _now;
  final _controller = StreamController<PriceTick>.broadcast();
  final _prices = <String, int>{};
  final _nextPulseBySymbol = <String, int>{};
  MarketTickRate _rate = MarketTickRate.normal;
  Timer? _timer;
  int _sequence = 0;

  @override
  Stream<PriceTick> get ticks => _controller.stream;

  @override
  MarketTickRate get rate => _rate;

  @override
  void start(List<Stock> stocks) {
    if (_controller.isClosed || _prices.isNotEmpty || stocks.isEmpty) return;
    for (final stock in stocks) {
      _prices[stock.symbol] = max(1, stock.initialPricePaise);
    }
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
    if (_controller.isClosed || _prices.isEmpty || _timer != null) return;
    final interval = Duration(
      microseconds:
          Duration.microsecondsPerSecond ~/
          (_rate.ticksPerStock * _pulsesPerWindow),
    );
    final symbols = _prices.keys.toList()..sort();
    _nextPulseBySymbol
      ..clear()
      ..addEntries(symbols.map((symbol) => MapEntry(symbol, _randomPulse())));
    _timer = Timer.periodic(interval, _emitDueTicks);
  }

  int _randomPulse() => 1 + _random.nextInt(_pulsesPerWindow);

  void _emitDueTicks(Timer timer) {
    final pulse = timer.tick;
    final due = [
      for (final entry in _nextPulseBySymbol.entries)
        if (entry.value <= pulse) entry.key,
    ];
    if (due.length > 1) due.shuffle(_random);
    for (final symbol in due) {
      final scheduled = _nextPulseBySymbol[symbol]!;
      // Give each symbol one independently jittered tick per rate window.
      // After a long suspension, skip stale windows instead of replaying them.
      final window = max(
        (scheduled - 1) ~/ _pulsesPerWindow,
        max(0, (pulse - 1) ~/ _pulsesPerWindow - 1),
      );
      _nextPulseBySymbol[symbol] =
          (window + 1) * _pulsesPerWindow + _randomPulse();
      _emitTick(symbol);
    }
  }

  void _emitTick(String symbol) {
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

import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/services/market_feed/market_feed.dart';
import 'package:zero_two_one/data/services/market_feed/mock_market_feed.dart';
import 'package:zero_two_one/data/services/mock_api_service.dart';

Stock _stock(String symbol, int price) => Stock(
  symbol: symbol,
  companyName: symbol,
  exchange: 'NSE',
  initialPricePaise: price,
  previousClosePaise: price,
);

void main() {
  final stocks = [
    for (final symbol in MockApiService.symbols) _stock(symbol, 10000),
  ];

  test('keeps the per-symbol rate at all four levels and preserves prices', () {
    fakeAsync((async) {
      final epoch = DateTime.utc(2026);
      final feed = MockMarketFeed(
        random: Random(21),
        now: async.getClock(epoch).now,
      );
      final ticks = <PriceTick>[];
      feed.ticks.listen(ticks.add);
      feed.start(stocks);

      var expectedSequence = 0;
      final prices = {
        for (final stock in stocks) stock.symbol: stock.initialPricePaise,
      };
      final directions = <int>{};
      for (final rate in MarketTickRate.values) {
        feed.setRate(rate);
        const sampleSeconds = 30;
        async.elapse(const Duration(seconds: sampleSeconds));
        expect(ticks, hasLength(sampleSeconds * rate.totalFor(stocks.length)));

        final bySymbol = <String, List<DateTime>>{};
        for (final tick in ticks) {
          final previous = prices[tick.symbol]!;
          final move = tick.pricePaise - previous;
          expect(tick.pricePaise, isPositive);
          expect(move.abs(), inInclusiveRange(1, max(1, previous ~/ 2500)));
          directions.add(move.sign);
          prices[tick.symbol] = tick.pricePaise;
          expect(tick.sequence, ++expectedSequence);
          bySymbol.putIfAbsent(tick.symbol, () => []).add(tick.timestamp);
        }
        expect(bySymbol.keys, unorderedEquals(MockApiService.symbols));
        for (final times in bySymbol.values) {
          expect(times, hasLength(sampleSeconds * rate.ticksPerStock));
          final intervals = [
            for (var index = 1; index < times.length; index++)
              times[index].difference(times[index - 1]),
          ];
          expect(intervals.toSet().length, greaterThan(1));
          expect(
            intervals.map((interval) => interval.inMicroseconds),
            everyElement(
              inInclusiveRange(
                1,
                2 * Duration.microsecondsPerSecond ~/ rate.ticksPerStock,
              ),
            ),
          );
        }
        final order = ticks.map((tick) => tick.symbol).toList();
        expect(
          order.take(10).toList(),
          isNot(equals(MockApiService.symbols.toList())),
        );
        expect(
          order.skip(1).indexed.any((entry) => entry.$2 == order[entry.$1]),
          isTrue,
          reason: '${rate.label} permits consecutive ticks for one symbol',
        );
        expect(
          ticks.map((tick) => tick.timestamp).toSet().length,
          lessThan(ticks.length),
          reason: '${rate.label} permits multiple symbols on the same pulse',
        );
        ticks.clear();
      }
      expect(directions, {-1, 1});
      feed.dispose();
      async.flushMicrotasks();
      expect(async.periodicTimerCount, 0);
    });
  });

  test(
    'duplicate starts and resumes create one timer and pause preserves price',
    () {
      fakeAsync((async) {
        final feed = MockMarketFeed(random: _StepRandom(true));
        final ticks = <PriceTick>[];
        feed.ticks.listen(ticks.add);
        final oneStock = [_stock('TEST', 100)];
        feed.start(oneStock);
        feed.start(oneStock);
        feed.resume();
        expect(async.periodicTimerCount, 1);
        async.elapse(const Duration(seconds: 1));
        expect(ticks.single.pricePaise, 101);

        feed.pause();
        feed.pause();
        feed.setRate(MarketTickRate.stress);
        feed.start(oneStock);
        async.elapse(const Duration(seconds: 2));
        expect(async.periodicTimerCount, 0);
        expect(ticks, hasLength(1));

        feed.resume();
        feed.resume();
        feed.setRate(MarketTickRate.stress);
        expect(async.periodicTimerCount, 1);
        async.elapse(const Duration(seconds: 1));
        expect(ticks, hasLength(6));
        expect(ticks.last.pricePaise, 106);

        feed.dispose();
        feed.resume();
        async.elapse(const Duration(seconds: 1));
        expect(ticks, hasLength(6));
        expect(async.periodicTimerCount, 0);
      });
    },
  );

  test('a downward move at one paise never produces zero', () {
    fakeAsync((async) {
      final feed = MockMarketFeed(random: _StepRandom(false));
      final ticks = <PriceTick>[];
      feed.ticks.listen(ticks.add);
      feed.start([_stock('TEST', 1)]);
      async.elapse(const Duration(seconds: 4));
      expect(ticks.map((tick) => tick.pricePaise), everyElement(1));
      expect(ticks, hasLength(4));
      feed.dispose();
    });
  });

  test('seeded scheduling and prices do not depend on input list order', () {
    List<(String, int, DateTime)> generate(int seed, List<Stock> input) =>
        fakeAsync((async) {
          final feed = MockMarketFeed(
            random: Random(seed),
            now: async.getClock(DateTime.utc(2026)).now,
          );
          final ticks = <(String, int, DateTime)>[];
          feed.ticks.listen(
            (tick) => ticks.add((tick.symbol, tick.pricePaise, tick.timestamp)),
          );
          feed.start(input);
          async.elapse(const Duration(seconds: 3));
          feed.dispose();
          return ticks;
        });

    final ticks = generate(21, stocks);
    expect(ticks, hasLength(30));
    expect(generate(21, stocks.reversed.toList()), ticks);
    expect(generate(22, stocks), isNot(ticks));
  });
}

class _StepRandom implements Random {
  _StepRandom(this.rising);

  final bool rising;

  @override
  bool nextBool() => rising;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;
}

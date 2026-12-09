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

  test('round-robins stocks at all four rates without resetting prices', () {
    fakeAsync((async) {
      final epoch = DateTime.utc(2026);
      final feed = MockMarketFeed(
        random: _StepRandom(true),
        now: async.getClock(epoch).now,
      );
      final ticks = <PriceTick>[];
      feed.ticks.listen(ticks.add);
      feed.start(stocks);

      var expectedSequence = 0;
      var expectedMove = 0;
      for (final rate in MarketTickRate.values) {
        feed.setRate(rate);
        async.elapse(const Duration(seconds: 1));
        expect(ticks.length, rate.totalFor(stocks.length));
        expect(
          ticks.take(10).map((tick) => tick.symbol),
          MockApiService.symbols.toList(),
        );
        for (var i = 0; i < ticks.length; i++) {
          final tick = ticks[i];
          expect(tick.pricePaise, 10000 + expectedMove + i ~/ 10 + 1);
          expect(tick.sequence, ++expectedSequence);
          expect(tick.timestamp.isAfter(epoch), isTrue);
        }
        expect(
          ticks.map((tick) => tick.timestamp).toSet(),
          hasLength(ticks.length),
        );
        expectedMove += rate.ticksPerStock;
        ticks.clear();
      }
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

  test('a seeded Random yields repeatable prices', () {
    List<int> generatedPrices(int seed) => fakeAsync((async) {
      final feed = MockMarketFeed(random: Random(seed));
      final prices = <int>[];
      feed.ticks.listen((tick) => prices.add(tick.pricePaise));
      feed.start(stocks);
      async.elapse(const Duration(seconds: 2));
      feed.dispose();
      return prices;
    });

    final prices = generatedPrices(21);
    expect(prices, hasLength(20));
    expect(generatedPrices(21), prices);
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

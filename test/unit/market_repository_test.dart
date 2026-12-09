import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';
import 'package:zero_two_one/core/constants/app_constants.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/repositories/market_repository.dart';
import 'package:zero_two_one/data/services/market_feed/market_feed.dart';
import 'package:zero_two_one/data/services/market_feed/mock_market_feed.dart';
import 'package:zero_two_one/data/services/mock_api_service.dart';
import 'package:zero_two_one/stores/market/market_store.dart';
import 'package:zero_two_one/stores/market/stock_quote_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late String fixture;
  setUpAll(() async {
    fixture = await rootBundle.loadString(AppConstants.stockFixture);
  });

  test('initializes once and updates only the affected symbol', () {
    fakeAsync((async) {
      var loads = 0;
      final store = MarketStore();
      final feed = _CountingFeed(MockMarketFeed(random: Random(10)));
      final repository = MarketRepository(
        MockApiService((_) async {
          loads++;
          return fixture;
        }),
        feed,
        store,
      );
      final initialization = repository.initialize();
      expect(repository.initialize(), same(initialization));
      async.flushMicrotasks();
      expect(store.status, MarketStatus.running);
      expect(store.quotes.keys, unorderedEquals(MockApiService.symbols));
      expect(async.periodicTimerCount, 1);

      final reliance = store.quotes['RELIANCE']!;
      final tcs = store.quotes['TCS']!;
      expect(reliance.ltpPaise, reliance.stock.initialPricePaise);
      var relianceReads = 0;
      var tcsReads = 0;
      final stopReliance = reaction(
        (_) => reliance.sequence,
        (_) => relianceReads++,
      );
      final stopTcs = reaction((_) => tcs.sequence, (_) => tcsReads++);

      repository.initialize();
      async.elapse(const Duration(milliseconds: 100));
      expect(loads, 1);
      expect(store.quotes['RELIANCE'], same(reliance));
      expect(reliance.previousTickPaise, reliance.stock.initialPricePaise);
      expect(reliance.ltpPaise, isNot(reliance.stock.initialPricePaise));
      expect(reliance.sequence, 1);
      expect(tcs.sequence, 0);
      expect((relianceReads, tcsReads), (1, 0));

      repository.pause();
      repository.setRate(MarketTickRate.stress);
      async.elapse(const Duration(seconds: 1));
      expect(store.rate, MarketTickRate.stress);
      expect(store.status, MarketStatus.paused);
      expect(async.periodicTimerCount, 0);
      expect(tcs.sequence, 0);
      repository.resume();
      async.elapse(const Duration(milliseconds: 20));
      expect(tcs.sequence, 2);
      expect((relianceReads, tcsReads), (1, 1));
      expect(feed.subscriptions, 1);
      expect(feed.cancellations, 0);

      stopReliance();
      stopTcs();
      repository.dispose();
      async.flushMicrotasks();
      expect(async.periodicTimerCount, 0);
      expect(store.status, MarketStatus.disposed);
      expect(feed.cancellations, 1);
    });
  });

  test('daily change and latest tick direction are independent', () {
    fakeAsync((async) {
      final store = MarketStore();
      final repository = MarketRepository(
        MockApiService((_) async => fixture),
        MockMarketFeed(),
        store,
      );
      repository.initialize();
      async.flushMicrotasks();
      final quote = store.quotes['RELIANCE']!;
      expect(quote.tickDirection, TickDirection.unchanged);
      final close = quote.stock.previousClosePaise;
      final opening = quote.ltpPaise;

      void tick(String symbol, int paise, int sequence) => store.applyTick(
        PriceTick(
          symbol: symbol,
          pricePaise: paise,
          timestamp: DateTime.utc(2026),
          sequence: sequence,
        ),
      );

      tick('RELIANCE', opening - 1, 10);
      expect(quote.tickDirection, TickDirection.down);
      expect(quote.previousTickPaise, opening);
      expect(quote.changePaise, opening - 1 - close);
      expect(
        quote.changePercent,
        closeTo((opening - 1 - close) * 100 / close, 0.000001),
      );
      expect(quote.changePercent, greaterThan(0));

      tick('UNKNOWN', 500, 11);
      tick('RELIANCE', 0, 11);
      tick('RELIANCE', 500, 9);
      expect(quote.ltpPaise, opening - 1);
      expect(quote.sequence, 10);
      repository.dispose();
      async.flushMicrotasks();
    });
  });

  test('publishes load errors and retries without leaving a timer behind', () {
    fakeAsync((async) {
      var attempts = 0;
      final store = MarketStore();
      final repository = MarketRepository(
        MockApiService((_) async => ++attempts == 1 ? '{' : fixture),
        MockMarketFeed(),
        store,
      );
      repository.initialize();
      async.flushMicrotasks();
      expect(store.status, MarketStatus.failed);
      expect(store.error, contains('malformed JSON'));
      expect(store.quotes, isEmpty);
      expect(async.periodicTimerCount, 0);

      repository.initialize();
      async.flushMicrotasks();
      expect(store.status, MarketStatus.running);
      expect(store.error, isNull);
      expect(attempts, 2);
      expect(async.periodicTimerCount, 1);
      repository.dispose();
      async.flushMicrotasks();
    });
  });

  test('disposal during load prevents a late subscription', () {
    fakeAsync((async) {
      final delayed = Completer<String>();
      final store = MarketStore();
      final repository = MarketRepository(
        MockApiService((_) => delayed.future),
        MockMarketFeed(),
        store,
      );
      repository.initialize();
      async.flushMicrotasks();
      expect(store.status, MarketStatus.loading);
      final disposal = repository.dispose();
      expect(repository.dispose(), same(disposal));
      delayed.complete(fixture);
      async.flushMicrotasks();
      expect(store.status, MarketStatus.disposed);
      expect(store.quotes, isEmpty);
      expect(async.periodicTimerCount, 0);
    });
  });
}

class _CountingFeed implements MarketFeed {
  _CountingFeed(this._feed);

  final MarketFeed _feed;
  int subscriptions = 0;
  int cancellations = 0;

  @override
  Stream<PriceTick> get ticks => Stream.multi((controller) {
    subscriptions++;
    final subscription = _feed.ticks.listen(controller.addSync);
    controller.onCancel = () {
      cancellations++;
      return subscription.cancel();
    };
  });

  @override
  MarketTickRate get rate => _feed.rate;

  @override
  void start(List<Stock> stocks) => _feed.start(stocks);

  @override
  void setRate(MarketTickRate rate) => _feed.setRate(rate);

  @override
  void pause() => _feed.pause();

  @override
  void resume() => _feed.resume();

  @override
  Future<void> dispose() => _feed.dispose();
}

import 'dart:async';

import '../../stores/market/market_store.dart';
import '../models/price_tick.dart';
import '../services/market_feed/market_feed.dart';
import '../services/mock_api_service.dart';

final class MarketRepository {
  MarketRepository(this._api, this._feed, this.store) {
    store.setRate(_feed.rate);
  }

  final MockApiService _api;
  final MarketFeed _feed;
  final MarketStore store;
  StreamSubscription<PriceTick>? _subscription;
  Future<void>? _initialization;
  Future<void>? _disposal;

  Future<void> initialize() {
    if (_disposal != null || _subscription != null) return Future.value();
    return _initialization ??= Future.microtask(_initialize);
  }

  Future<void> _initialize() async {
    if (_disposal != null) return;
    store.setStatus(MarketStatus.loading);
    try {
      final stocks = await _api.loadStocks();
      if (_disposal != null) return;
      store.registerStocks(stocks);
      _subscription = _feed.ticks.listen(store.applyTick);
      _feed.start(stocks);
      store.setStatus(MarketStatus.running);
    } catch (error) {
      _feed.pause();
      await _subscription?.cancel();
      _subscription = null;
      if (_disposal == null) {
        store.setStatus(
          MarketStatus.failed,
          error: error is FormatException
              ? error.message
              : 'Could not initialize the market simulation.',
        );
      }
    } finally {
      _initialization = null;
    }
  }

  void setRate(MarketTickRate rate) {
    if (_disposal != null) return;
    _feed.setRate(rate);
    store.setRate(rate);
  }

  void pause() {
    if (store.status != MarketStatus.running) return;
    _feed.pause();
    store.setStatus(MarketStatus.paused);
  }

  void resume() {
    if (store.status != MarketStatus.paused) return;
    _feed.resume();
    store.setStatus(MarketStatus.running);
  }

  Future<void> dispose() => _disposal ??= Future.microtask(() async {
    _feed.pause();
    store.setStatus(MarketStatus.disposed);
    await _subscription?.cancel();
    _subscription = null;
    await _feed.dispose();
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:ui' show FrameTiming, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:zero_two_one/app.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/data/models/order_model.dart';
import 'package:zero_two_one/data/repositories/market_repository.dart';
import 'package:zero_two_one/data/repositories/mock_auth_repository.dart';
import 'package:zero_two_one/data/repositories/trading_repository.dart';
import 'package:zero_two_one/data/repositories/watchlist_repository.dart';
import 'package:zero_two_one/data/services/market_feed/market_feed.dart';
import 'package:zero_two_one/data/services/mock_api_service.dart';
import 'package:zero_two_one/modules/auth/controllers/auth_controller.dart';
import 'package:zero_two_one/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:zero_two_one/stores/market/market_store.dart';

import 'android_storage_check.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kProfileMode) throw StateError('Run this benchmark with --profile.');
  final native = AndroidStorageCheck();
  if (await native.verifyRestartIfPending()) return;

  // Keep benchmark holdings, session and watchlist outside the installed demo data.
  final storage = _MemoryStorage();
  Get.put<LocalStorage>(storage, permanent: true);
  final auth = Get.put(
    MockAuthRepository(
      storage,
      const FlutterSecureStorage(
        aOptions: AndroidOptions(storageNamespace: 'zero2one_profile'),
        iOptions: IOSOptions(accountName: 'zero2one_profile'),
      ),
    ),
    permanent: true,
  );
  const pin = '2047';
  await auth.saveMpin(pin);
  final watchlists = WatchlistRepository(storage);
  await watchlists.save([
    watchlists.create('Benchmark').copyWith(symbols: MockApiService.symbols),
  ]);

  runApp(const MyApp());
  await _waitForDashboard(pin);
  final market = Get.find<MarketRepository>();
  final trading = Get.find<TradingRepository>();
  final dashboard = Get.find<DashboardController>();
  for (final symbol in market.store.quotes.keys) {
    await trading.placeMarketOrder(
      symbol: symbol,
      side: OrderSide.buy,
      quantity: 1,
    );
  }

  for (final rate in [MarketTickRate.stress, MarketTickRate.extreme]) {
    market.setRate(rate);
    dashboard.select(DashboardDestination.market);
    await _sample('Market', rate, market.store);
    dashboard.showHoldings();
    await _sample('Holdings', rate, market.store);
  }
  market.pause();
  debugPrint('021_PROFILE_COMPLETE');
  await native.prepareRestart();
}

Future<void> _waitForDashboard(String pin) async {
  var enteredPin = false;
  final time = Stopwatch()..start();
  while (time.elapsed < const Duration(seconds: 15)) {
    if (!enteredPin && Get.isRegistered<AuthController>()) {
      final auth = Get.find<AuthController>();
      if (auth.stage == AuthStage.unlock && !auth.busy) {
        enteredPin = true;
        for (final digit in pin.split('')) {
          await auth.enterDigit(int.parse(digit));
        }
      }
    }
    if (Get.isRegistered<DashboardController>() &&
        Get.find<AuthController>().stage == AuthStage.authenticated &&
        Get.find<MarketStore>().status == MarketStatus.running) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  throw StateError('Dashboard or market feed failed to initialize.');
}

Future<void> _sample(
  String screen,
  MarketTickRate rate,
  MarketStore market,
) async {
  await Future<void>.delayed(const Duration(seconds: 2));
  final binding = WidgetsBinding.instance;
  final frames = <FrameTiming>[];
  final refreshRate =
      PlatformDispatcher.instance.views.first.display.refreshRate;
  final budgetMs = refreshRate > 0 ? 1000 / refreshRate : 1000 / 60;
  int sequence() => market.quotes.values
      .map((quote) => quote.sequence)
      .reduce((left, right) => left > right ? left : right);

  final firstSequence = sequence();
  final timer = Stopwatch()..start();
  final callback = frames.addAll;
  binding.addTimingsCallback(callback);
  await Future<void>.delayed(const Duration(seconds: 10));
  binding.removeTimingsCallback(callback);
  timer.stop();
  final ticks = sequence() - firstSequence;
  debugPrint(
    '021_PROFILE ${jsonEncode({'screen': screen, 'targetTicksPerSecond': rate.totalFor(market.quotes.length), 'sampleSeconds': timer.elapsedMicroseconds / 1000000, 'ticks': ticks, 'refreshHz': refreshRate, 'framesReported': frames.length, 'uiP95Ms': _percentile(frames.map((frame) => frame.buildDuration), .95), 'rasterP95Ms': _percentile(frames.map((frame) => frame.rasterDuration), .95), 'overBudgetEitherThread': frames.where((frame) => frame.buildDuration.inMicroseconds / 1000 > budgetMs || frame.rasterDuration.inMicroseconds / 1000 > budgetMs).length})}',
  );
}

double? _percentile(Iterable<Duration> times, double percentile) {
  final sorted = times.map((duration) => duration.inMicroseconds).toList()
    ..sort();
  return sorted.isEmpty
      ? null
      : sorted[(sorted.length * percentile).ceil() - 1] / 1000;
}

class _MemoryStorage implements LocalStorage {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> remove(String key) async => _values.remove(key);
}

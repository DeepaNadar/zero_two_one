import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/app_exception.dart';
import '../../core/storage/local_storage.dart';
import '../../core/storage/preferences_storage.dart';
import '../../data/repositories/market_repository.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../data/repositories/trading_repository.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../stores/market/market_store.dart';
import '../../stores/portfolio/portfolio_store.dart';

class InitialBinding extends Bindings {
  InitialBinding(this._market);

  final MarketRepository _market;
  PortfolioStore? _portfolio;
  bool _ownsStorage = false;
  bool _ownsAuthRepository = false;

  @override
  void dependencies() {
    Get.put<MarketRepository>(_market, permanent: true);
    Get.put<MarketStore>(_market.store, permanent: true);
    unawaited(_market.initialize());

    if (!Get.isRegistered<LocalStorage>()) {
      Get.put<LocalStorage>(
        PreferencesStorage(SharedPreferencesAsync()),
        permanent: true,
      );
      _ownsStorage = true;
    }
    final trading = Get.put(
      TradingRepository(Get.find<LocalStorage>(), _market.store),
      permanent: true,
    );
    _portfolio = Get.put<PortfolioStore>(
      PortfolioStore(trading, _market.store),
      permanent: true,
    );
    unawaited(_restoreTrading(trading));
    if (!Get.isRegistered<MockAuthRepository>()) {
      Get.put(
        MockAuthRepository(
          Get.find<LocalStorage>(),
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
          ),
        ),
        permanent: true,
      );
      _ownsAuthRepository = true;
    }
    Get.put(AuthController(Get.find<MockAuthRepository>()), permanent: true);
  }

  void dispose() {
    _portfolio?.dispose();
    if (!Get.isRegistered<MarketRepository>() ||
        !identical(Get.find<MarketRepository>(), _market)) {
      return;
    }
    Get.delete<AuthController>(force: true);
    if (_ownsAuthRepository) Get.delete<MockAuthRepository>(force: true);
    Get.delete<PortfolioStore>(force: true);
    Get.delete<TradingRepository>(force: true);
    Get.delete<MarketStore>(force: true);
    Get.delete<MarketRepository>(force: true);
    if (_ownsStorage) Get.delete<LocalStorage>(force: true);
  }

  Future<void> _restoreTrading(TradingRepository trading) async {
    try {
      await trading.initialize();
    } on StorageException {
      // The repository exposes the error to screens that use trading data.
    }
  }
}

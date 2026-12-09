import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/local_storage.dart';
import '../../core/storage/preferences_storage.dart';
import '../../data/repositories/market_repository.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../stores/market/market_store.dart';

class InitialBinding extends Bindings {
  InitialBinding(this._market);

  final MarketRepository _market;

  @override
  void dependencies() {
    Get.put<MarketRepository>(_market, permanent: true);
    Get.put<MarketStore>(_market.store, permanent: true);
    unawaited(_market.initialize());

    Get.lazyPut<LocalStorage>(
      () => PreferencesStorage(SharedPreferencesAsync()),
      fenix: true,
    );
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
    }
    Get.put(AuthController(Get.find<MockAuthRepository>()), permanent: true);
  }
}

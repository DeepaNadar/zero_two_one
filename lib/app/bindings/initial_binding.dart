import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/local_storage.dart';
import '../../core/storage/preferences_storage.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../modules/auth/controllers/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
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

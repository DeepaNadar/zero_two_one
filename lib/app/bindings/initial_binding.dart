import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/local_storage.dart';
import '../../core/storage/preferences_storage.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocalStorage>(
      () => PreferencesStorage(SharedPreferencesAsync()),
      fenix: true,
    );
  }
}

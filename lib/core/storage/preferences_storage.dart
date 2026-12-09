import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../errors/app_exception.dart';
import 'local_storage.dart';

final class PreferencesStorage implements LocalStorage {
  const PreferencesStorage(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read(String key) => _run(() => _preferences.getString(key));

  @override
  Future<void> write(String key, String value) =>
      _run(() => _preferences.setString(key, value));

  @override
  Future<void> remove(String key) => _run(() => _preferences.remove(key));

  Future<T> _run<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PlatformException catch (error) {
      throw StorageException('Could not access local storage.', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('Local storage is unavailable.', cause: error);
    }
  }
}

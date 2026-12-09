import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/errors/app_exception.dart';
import '../../core/storage/local_storage.dart';
import '../../core/utils/validators.dart';

final class MockAuthRepository {
  const MockAuthRepository(this._preferences, this._secureStorage);

  static const username = 'trader';
  static const password = 'Trader@123';
  static const _mpinKey = 'demo.auth.mpin';
  static const _sessionKey = 'demo.auth.session';

  final LocalStorage _preferences;
  final FlutterSecureStorage _secureStorage;

  bool verifyPassword(String inputUsername, String inputPassword) =>
      inputUsername.trim() == username && inputPassword == password;

  Future<bool> hasSession() async =>
      await _preferences.read(_sessionKey) == username;

  Future<void> startSession() => _preferences.write(_sessionKey, username);

  Future<void> endSession() => _preferences.remove(_sessionKey);

  Future<bool> hasMpin() async => Validators.mpin(await _readMpin()) == null;

  Future<bool> verifyMpin(String input) async =>
      Validators.mpin(input) == null && await _readMpin() == input;

  Future<void> saveMpin(String input) {
    final error = Validators.mpin(input);
    if (error != null) throw ValidationException(error);
    return _accessMpin(() => _secureStorage.write(key: _mpinKey, value: input));
  }

  Future<String?> _readMpin() =>
      _accessMpin(() => _secureStorage.read(key: _mpinKey));

  Future<T> _accessMpin<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PlatformException catch (error) {
      throw StorageException('Could not access your MPIN.', cause: error);
    } on MissingPluginException catch (error) {
      throw StorageException('MPIN storage is unavailable.', cause: error);
    }
  }
}

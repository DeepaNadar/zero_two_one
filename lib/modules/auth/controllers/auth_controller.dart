import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/mock_auth_repository.dart';

enum AuthStage { splash, password, setup, confirm, unlock, authenticated }

class AuthController extends GetxController {
  AuthController(this._repository);

  final MockAuthRepository _repository;
  AuthStage stage = AuthStage.splash;
  bool busy = false;
  bool hasMpin = false;
  String? error;
  String _digits = '';
  String? _firstMpin;

  int get enteredDigits => _digits.length;

  @override
  void onReady() {
    super.onReady();
    restore();
  }

  Future<void> restore() => _perform(() async {
    if (await _repository.hasSession()) {
      _openDashboard();
      return;
    }
    hasMpin = await _repository.hasMpin();
    _show(hasMpin ? AuthStage.unlock : AuthStage.password);
  });

  Future<void> signIn(String username, String password) => _perform(() async {
    if (!_repository.verifyPassword(username, password)) {
      error = 'Username or password is incorrect.';
    } else if (hasMpin) {
      await _startSession();
    } else {
      _show(AuthStage.setup);
    }
  });

  void usePassword() {
    if (busy) return;
    _firstMpin = null;
    _show(AuthStage.password);
    update();
  }

  void backFromPassword() {
    if (busy || !hasMpin) return;
    _show(AuthStage.unlock);
    update();
  }

  void eraseDigit() {
    if (busy || _digits.isEmpty) return;
    _digits = _digits.substring(0, _digits.length - 1);
    update();
  }

  Future<void> enterDigit(int digit) async {
    if (busy ||
        digit < 0 ||
        digit > 9 ||
        _digits.length >= AppConstants.mpinLength) {
      return;
    }
    error = null;
    _digits += digit.toString();
    if (_digits.length < AppConstants.mpinLength) {
      update();
      return;
    }

    final input = _digits;
    _digits = '';
    await _perform(() async {
      switch (stage) {
        case AuthStage.setup:
          _firstMpin = input;
          _show(AuthStage.confirm);
        case AuthStage.confirm:
          if (input != _firstMpin) {
            _firstMpin = null;
            _show(AuthStage.setup);
            error = 'MPINs did not match. Choose your MPIN again.';
            return;
          }
          await _repository.saveMpin(input);
          hasMpin = true;
          _firstMpin = null;
          _show(AuthStage.unlock);
          await _startSession();
        case AuthStage.unlock:
          if (await _repository.verifyMpin(input)) {
            await _startSession();
          } else {
            error = 'Incorrect MPIN. Try again.';
          }
        case AuthStage.splash || AuthStage.password || AuthStage.authenticated:
          return;
      }
    });
  }

  Future<void> signOut() async {
    await _perform(() async {
      await _repository.endSession();
      if (isClosed) return;
      // A restored session may still need to read secure storage.
      _show(hasMpin ? AuthStage.unlock : AuthStage.splash);
      Get.offAllNamed<void>(AppRoutes.auth);
    });
    if (!isClosed && stage == AuthStage.splash) await restore();
  }

  Future<void> _startSession() async {
    await _repository.startSession();
    _openDashboard();
  }

  void _openDashboard() {
    if (isClosed) return;
    _show(AuthStage.authenticated);
    Get.offAllNamed<void>(AppRoutes.dashboard);
  }

  void _show(AuthStage value) {
    stage = value;
    _digits = '';
    error = null;
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (busy || isClosed) return;
    busy = true;
    error = null;
    update();
    try {
      await action();
    } on AppException catch (exception) {
      error = exception.message;
    } finally {
      busy = false;
      if (!isClosed) update();
    }
  }
}

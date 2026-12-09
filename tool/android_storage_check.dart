import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/core/storage/preferences_storage.dart';
import 'package:zero_two_one/data/models/order_model.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/repositories/mock_auth_repository.dart';
import 'package:zero_two_one/data/repositories/trading_repository.dart';
import 'package:zero_two_one/data/repositories/watchlist_repository.dart';
import 'package:zero_two_one/stores/market/market_store.dart';

const _checkpoint = 'restart-checkpoint';
const _auditMpin = '2047';

class AndroidStorageCheck {
  AndroidStorageCheck()
    : _storage = _AuditStorage(PreferencesStorage(SharedPreferencesAsync()));

  final _AuditStorage _storage;
  final _credentials = const FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: '021_phase7_audit'),
  );
  final _market = MarketStore()
    ..registerStocks(const [
      Stock(
        symbol: 'TCS',
        companyName: 'Tata Consultancy Services',
        exchange: 'NSE',
        initialPricePaise: 12509,
        previousClosePaise: 12500,
      ),
    ]);

  Future<bool> verifyRestartIfPending() async {
    if (!Platform.isAndroid) return false;
    final id = await _storage.read(_checkpoint);
    if (id == null) return false;

    final watchlists = await WatchlistRepository(_storage).load();
    _check(
      listEquals(watchlists.map((list) => list.name).toList(), [
        'Second',
        'First',
      ]),
      'watchlist order',
    );
    _check(listEquals(watchlists.first.symbols, ['TCS', 'ITC']), 'scrip order');
    final repository = TradingRepository(_storage, _market);
    final state = await repository.initialize();
    _check(
      state.wallet.balancePaise ==
          TradingRepository.initialBalancePaise - 25018,
      'wallet',
    );
    _check(
      state.holdings['TCS']?.quantity == 2 &&
          state.holdings['TCS']?.costBasisPaise == 25018,
      'holdings',
    );
    _check(
      state.orders.single.id == id &&
          state.orders.single.executionPricePaise == 12509,
      'executed fill',
    );

    final auth = MockAuthRepository(_storage, _credentials);
    _check(
      await auth.hasSession() && await auth.verifyMpin(_auditMpin),
      'session and MPIN',
    );
    await auth.endSession();
    _check(
      !await auth.hasSession() && await auth.verifyMpin(_auditMpin),
      'sign-out preserves MPIN',
    );

    await repository.resetDemo();
    final reset = await TradingRepository(_storage, _market).initialize();
    _check(
      reset.wallet.balancePaise == TradingRepository.initialBalancePaise &&
          reset.orders.isEmpty &&
          reset.holdings.isEmpty,
      'persisted reset',
    );
    await _credentials.delete(key: 'demo.auth.mpin');
    await _storage.cleanUp();
    debugPrint('021_NATIVE_STORAGE_RESTART_PASS');
    return true;
  }

  Future<void> prepareRestart() async {
    if (!Platform.isAndroid) return;
    final watchlists = WatchlistRepository(_storage);
    await watchlists.save([
      watchlists.create('Second').copyWith(symbols: ['TCS', 'ITC']),
      watchlists.create('First').copyWith(symbols: ['RELIANCE']),
    ]);
    final auth = MockAuthRepository(_storage, _credentials);
    await auth.saveMpin(_auditMpin);
    await auth.startSession();
    final order = await TradingRepository(
      _storage,
      _market,
    ).placeMarketOrder(symbol: 'TCS', side: OrderSide.buy, quantity: 2);
    await _storage.write(_checkpoint, order.id);
    debugPrint('021_NATIVE_STORAGE_READY_FOR_RESTART');
  }

  void _check(bool condition, String label) {
    if (!condition) {
      throw StateError('021 native storage check failed for $label.');
    }
  }
}

class _AuditStorage implements LocalStorage {
  _AuditStorage(this._storage);

  final LocalStorage _storage;
  final _keys = <String>{};

  String _key(String key) {
    final scoped = '021.phase7.audit.$key';
    _keys.add(scoped);
    return scoped;
  }

  @override
  Future<String?> read(String key) => _storage.read(_key(key));

  @override
  Future<void> write(String key, String value) =>
      _storage.write(_key(key), value);

  @override
  Future<void> remove(String key) => _storage.remove(_key(key));

  Future<void> cleanUp() async {
    for (final key in _keys) {
      await _storage.remove(key);
    }
  }
}

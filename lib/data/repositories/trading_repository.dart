import 'dart:math';

import 'package:mobx/mobx.dart';

import '../../core/errors/app_exception.dart';
import '../../core/storage/local_storage.dart';
import '../../stores/market/market_store.dart';
import '../models/holding.dart';
import '../models/order_model.dart';
import '../models/trading_state.dart';
import '../models/wallet.dart';
import '../services/mock_api_service.dart';
import '../services/trading_limits.dart';
import '../services/trading_snapshot_codec.dart';

final class TradingRepository {
  TradingRepository(this._storage, this._market, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const initialBalancePaise = 100000000;
  static const _key = 'trading.snapshot.v1';

  final LocalStorage _storage;
  final MarketStore _market;
  final DateTime Function() _now;
  final _random = Random.secure();
  final _state = Observable<TradingState?>(null);
  final _initializationError = Observable<String?>(null);
  Future<TradingState>? _initializing;
  Future<TradingState>? _resetting;
  bool _writing = false;

  TradingState? get state => _state.value;
  String? get initializationError => _initializationError.value;

  Future<TradingState> initialize() {
    if (_resetting case final pending?) return pending;
    if (state case final current?) return Future.value(current);
    return _initializing ??= Future.microtask(_load);
  }

  Future<TradingState> _load() async {
    runInAction(() => _initializationError.value = null);
    try {
      final String? source;
      try {
        source = await _storage.read(_key);
      } catch (error) {
        throw StorageException(
          'Could not load trading data. Try again.',
          cause: error,
        );
      }
      if (source == null) {
        final initial = _initialState();
        await _save(initial);
        return initial;
      }

      final TradingState loaded;
      try {
        loaded = TradingSnapshotCodec.decode(source);
      } on FormatException catch (error) {
        throw StorageException(
          'Saved trading data could not be read.',
          cause: error,
        );
      }
      runInAction(() => _state.value = loaded);
      return loaded;
    } on StorageException catch (error) {
      runInAction(() => _initializationError.value = error.message);
      rethrow;
    } finally {
      _initializing = null;
    }
  }

  Future<OrderModel> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    _beginWrite();
    try {
      if (!MockApiService.symbols.contains(symbol)) {
        throw const ValidationException('This stock is unavailable.');
      }
      if (quantity <= 0 || quantity > TradingLimits.maxOrderQuantity) {
        throw const ValidationException(
          'Enter a whole quantity between 1 and 10,00,000.',
        );
      }

      final current = state ?? await initialize();
      final price = _market.quotes[symbol]?.ltpPaise;
      if (price == null || price <= 0) {
        throw const ValidationException(
          'Market price is unavailable. Try again once quotes are loaded.',
        );
      }
      final value = TradingLimits.orderValuePaise(price, quantity);
      if (value == null) {
        throw const ValidationException('Order value is too large.');
      }

      final holdings = Map<String, Holding>.of(current.holdings);
      final holding = holdings[symbol];
      final balance = current.wallet.balancePaise;
      final int nextBalance;
      switch (side) {
        case OrderSide.buy:
          if (value > balance) {
            throw const ValidationException('Insufficient wallet balance.');
          }
          holdings[symbol] = Holding(
            symbol: symbol,
            quantity: (holding?.quantity ?? 0) + quantity,
            costBasisPaise: _sum(holding?.costBasisPaise ?? 0, value),
          );
          nextBalance = balance - value;
        case OrderSide.sell:
          if (holding == null || quantity > holding.quantity) {
            throw const ValidationException(
              'Insufficient holdings for this sell order.',
            );
          }
          final remaining = holding.quantity - quantity;
          if (remaining == 0) {
            holdings.remove(symbol);
          } else {
            // Floor the sold basis. Any fractional paise stays with the holding.
            final soldBasis =
                (BigInt.from(holding.costBasisPaise) *
                        BigInt.from(quantity) ~/
                        BigInt.from(holding.quantity))
                    .toInt();
            holdings[symbol] = Holding(
              symbol: symbol,
              quantity: remaining,
              costBasisPaise: holding.costBasisPaise - soldBasis,
            );
          }
          nextBalance = _sum(balance, value);
      }

      final order = OrderModel(
        id: _newOrderId(),
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPricePaise: price,
        executedValuePaise: value,
        executedAt: _now().toUtc(),
        status: OrderStatus.executed,
      );
      await _save(
        TradingState(
          wallet: Wallet(balancePaise: nextBalance),
          holdings: holdings,
          orders: [...current.orders, order],
        ),
      );
      return order;
    } finally {
      _writing = false;
    }
  }

  /// Explicitly replaces the entire local demo snapshot, including order history.
  Future<TradingState> resetDemo() {
    _beginWrite();
    return _resetting = Future.microtask(_reset);
  }

  Future<TradingState> _reset() async {
    try {
      try {
        await _initializing;
      } on StorageException {
        // An explicit reset can replace an unreadable snapshot.
      }
      final initial = _initialState();
      await _save(initial);
      return initial;
    } finally {
      _resetting = null;
      _writing = false;
    }
  }

  void _beginWrite() {
    if (_writing) {
      throw const ValidationException(
        'A trading update is already in progress.',
      );
    }
    _writing = true;
  }

  TradingState _initialState() =>
      TradingState(wallet: const Wallet(balancePaise: initialBalancePaise));

  Future<void> _save(TradingState next) async {
    try {
      await _storage.write(_key, TradingSnapshotCodec.encode(next));
    } catch (error) {
      throw StorageException(
        'Could not save trading data. Try again.',
        cause: error,
      );
    }
    runInAction(() {
      _state.value = next;
      _initializationError.value = null;
    });
  }

  int _sum(int left, int right) {
    if (right > TradingLimits.maxPaise - left) {
      throw const ValidationException(
        'The resulting balance or cost basis is too large.',
      );
    }
    return left + right;
  }

  String _newOrderId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

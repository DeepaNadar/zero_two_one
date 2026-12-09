import 'dart:convert';

import '../models/holding.dart';
import '../models/order_model.dart';
import '../models/trading_state.dart';
import '../models/wallet.dart';
import 'mock_api_service.dart';
import 'trading_limits.dart';

abstract final class TradingSnapshotCodec {
  static const _version = 1;

  static String encode(TradingState state) => jsonEncode({
    'version': _version,
    'balancePaise': state.wallet.balancePaise,
    'holdings': [
      for (final holding in state.holdings.values)
        {
          'symbol': holding.symbol,
          'quantity': holding.quantity,
          'costBasisPaise': holding.costBasisPaise,
        },
    ],
    'orders': [
      for (final order in state.orders)
        {
          'id': order.id,
          'symbol': order.symbol,
          'side': order.side.name,
          'quantity': order.quantity,
          'executionPricePaise': order.executionPricePaise,
          'executedValuePaise': order.executedValuePaise,
          'executedAt': order.executedAt.toUtc().toIso8601String(),
          'status': order.status.name,
        },
    ],
  });

  static TradingState decode(String snapshot) {
    final Object? data = jsonDecode(snapshot);
    if (data is! Map<String, dynamic> || data['version'] != _version) {
      throw const FormatException('Unsupported trading snapshot.');
    }

    final holdings = <String, Holding>{};
    for (final row in _rows(data['holdings'])) {
      final symbol = _symbol(row['symbol']);
      final quantity = _integer(row['quantity'], minimum: 1);
      final basis = _integer(row['costBasisPaise'], minimum: quantity);
      if (holdings.containsKey(symbol)) {
        throw const FormatException('Duplicate holding in trading snapshot.');
      }
      holdings[symbol] = Holding(
        symbol: symbol,
        quantity: quantity,
        costBasisPaise: basis,
      );
    }

    final orders = <OrderModel>[];
    final ids = <String>{};
    for (final row in _rows(data['orders'])) {
      final id = row['id'];
      final timestamp = row['executedAt'];
      final executedAt = timestamp is String
          ? DateTime.tryParse(timestamp)
          : null;
      final side = switch (row['side']) {
        'buy' => OrderSide.buy,
        'sell' => OrderSide.sell,
        _ => throw const FormatException('Invalid order side.'),
      };
      final quantity = _integer(row['quantity'], minimum: 1);
      final price = _integer(row['executionPricePaise'], minimum: 1);
      final total = _integer(row['executedValuePaise'], minimum: 1);
      if (id is! String ||
          id.isEmpty ||
          !ids.add(id) ||
          executedAt == null ||
          row['status'] != OrderStatus.executed.name ||
          total != TradingLimits.orderValuePaise(price, quantity)) {
        throw const FormatException('Invalid order in trading snapshot.');
      }
      orders.add(
        OrderModel(
          id: id,
          symbol: _symbol(row['symbol']),
          side: side,
          quantity: quantity,
          executionPricePaise: price,
          executedValuePaise: total,
          executedAt: executedAt.toUtc(),
          status: OrderStatus.executed,
        ),
      );
    }

    return TradingState(
      wallet: Wallet(balancePaise: _integer(data['balancePaise'])),
      holdings: holdings,
      orders: orders,
    );
  }

  static Iterable<Map<String, dynamic>> _rows(Object? value) {
    if (value is List && value.every((row) => row is Map<String, dynamic>)) {
      return value.cast<Map<String, dynamic>>();
    }
    throw const FormatException('Invalid trading snapshot records.');
  }

  static String _symbol(Object? value) {
    if (value is String && MockApiService.symbols.contains(value)) return value;
    throw const FormatException('Unknown stock symbol in trading snapshot.');
  }

  static int _integer(Object? value, {int minimum = 0}) {
    if (value is int && value >= minimum && value <= TradingLimits.maxPaise) {
      return value;
    }
    throw const FormatException('Invalid integer in trading snapshot.');
  }
}

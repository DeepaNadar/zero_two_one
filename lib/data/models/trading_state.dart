import 'holding.dart';
import 'order_model.dart';
import 'wallet.dart';

final class TradingState {
  TradingState({
    required this.wallet,
    Map<String, Holding> holdings = const {},
    List<OrderModel> orders = const [],
  }) : holdings = Map.unmodifiable(holdings),
       orders = List.unmodifiable(orders);

  final Wallet wallet;
  final Map<String, Holding> holdings;

  /// Executed orders in submission order, oldest first.
  final List<OrderModel> orders;
}

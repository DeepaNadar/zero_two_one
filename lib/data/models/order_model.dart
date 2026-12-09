enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);
  final String label;
}

enum OrderStatus { executed }

final class OrderModel {
  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.executedValuePaise,
    required this.executedAt,
    required this.status,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int executedValuePaise;
  final DateTime executedAt;
  final OrderStatus status;
}

final class PriceTick {
  const PriceTick({
    required this.symbol,
    required this.pricePaise,
    required this.timestamp,
    required this.sequence,
  });

  final String symbol;
  final int pricePaise;
  final DateTime timestamp;
  final int sequence;
}

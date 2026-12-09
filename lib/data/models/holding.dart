final class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.costBasisPaise,
  }) : assert(quantity > 0);

  final String symbol;
  final int quantity;
  final int costBasisPaise;

  /// Display average, rounded to the nearest paise with halves rounded up.
  int get averagePurchasePricePaise {
    final whole = costBasisPaise ~/ quantity;
    final remainder = costBasisPaise % quantity;
    return whole + (remainder >= quantity - remainder ? 1 : 0);
  }
}

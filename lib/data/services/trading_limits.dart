abstract final class TradingLimits {
  static const maxOrderQuantity = 1000000;

  // Exact integer range shared by the native and web Dart runtimes.
  static const maxPaise = 9007199254740991;

  static int? orderValuePaise(int pricePaise, int quantity) {
    if (pricePaise <= 0 ||
        quantity <= 0 ||
        quantity > maxOrderQuantity ||
        pricePaise > maxPaise ~/ quantity) {
      return null;
    }
    return pricePaise * quantity;
  }
}

final class Stock {
  const Stock({
    required this.symbol,
    required this.companyName,
    required this.exchange,
    required this.initialPricePaise,
    required this.previousClosePaise,
  });

  final String symbol;
  final String companyName;
  final String exchange;
  final int initialPricePaise;
  final int previousClosePaise;
}

import '../../models/price_tick.dart';
import '../../models/stock.dart';

enum MarketTickRate {
  normal(1, 'Normal'),
  fast(2, 'Fast'),
  stress(5, 'Stress'),
  extreme(10, 'Extreme');

  const MarketTickRate(this.ticksPerStock, this.label);

  final int ticksPerStock;
  final String label;

  int totalFor(int stockCount) => ticksPerStock * stockCount;
}

abstract interface class MarketFeed {
  Stream<PriceTick> get ticks;
  MarketTickRate get rate;

  void start(List<Stock> stocks);
  void setRate(MarketTickRate rate);
  void pause();
  void resume();
  Future<void> dispose();
}

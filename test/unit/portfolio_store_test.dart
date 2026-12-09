import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';
import 'package:zero_two_one/core/errors/app_exception.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/data/models/order_model.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/repositories/trading_repository.dart';
import 'package:zero_two_one/stores/market/market_store.dart';
import 'package:zero_two_one/stores/portfolio/portfolio_store.dart';

void main() {
  const stocks = [
    Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      exchange: 'NSE',
      initialPricePaise: 10000,
      previousClosePaise: 10000,
    ),
    Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      exchange: 'NSE',
      initialPricePaise: 40000,
      previousClosePaise: 40000,
    ),
  ];

  late _Storage storage;
  late MarketStore market;
  late TradingRepository trading;
  late PortfolioStore portfolio;
  late int sequence;

  setUp(() async {
    storage = _Storage();
    market = MarketStore()..registerStocks(stocks);
    trading = TradingRepository(storage, market);
    portfolio = PortfolioStore(trading, market);
    sequence = 0;
    await trading.initialize();
  });

  tearDown(() => portfolio.dispose());

  void tick(String symbol, int paise) => market.applyTick(
    PriceTick(
      symbol: symbol,
      pricePaise: paise,
      timestamp: DateTime.utc(2026),
      sequence: ++sequence,
    ),
  );

  Future<OrderModel> buy(String symbol, int quantity) =>
      trading.placeMarketOrder(
        symbol: symbol,
        side: OrderSide.buy,
        quantity: quantity,
      );

  Future<OrderModel> sell(String symbol, int quantity) =>
      trading.placeMarketOrder(
        symbol: symbol,
        side: OrderSide.sell,
        quantity: quantity,
      );

  test(
    'buy creates a holding and later fills reuse the quote and holding store',
    () async {
      await buy('RELIANCE', 2);
      final holding = portfolio.holdings['RELIANCE']!;
      expect(holding.quote, same(market.quotes['RELIANCE']));
      expect(holding.quantity, 2);
      expect(holding.averageCostPaise, 10000);
      tick('RELIANCE', 16000);
      await buy('RELIANCE', 1);
      expect(portfolio.holdings['RELIANCE'], same(holding));
      expect(holding.quantity, 3);
      expect(holding.averageCostPaise, 12000);
      expect(holding.currentValuePaise, 48000);
      expect(holding.unrealizedPnlPaise, 12000);

      await sell('RELIANCE', 1);
      expect(portfolio.holdings['RELIANCE'], same(holding));
      expect(holding.quantity, 2);
      expect(holding.costBasisPaise, 24000);
      expect(holding.unrealizedPnlPaise, 8000);
      await sell('RELIANCE', 2);
      expect(portfolio.holdings, isEmpty);
      expect(portfolio.holdingsCount, 0);
    },
  );

  test(
    'reactive aggregate uses exact bases and a weighted percentage',
    () async {
      await buy('RELIANCE', 2);
      await buy('TCS', 1);
      final updates = <int?>[];
      final stop = reaction(
        (_) => portfolio.totalUnrealizedPnlPaise,
        updates.add,
      );
      addTearDown(stop.call);

      tick('RELIANCE', 13000);
      tick('TCS', 39000);
      expect(updates, [6000, 5000]);
      expect(portfolio.totalInvestedPaise, 60000);
      expect(portfolio.totalCurrentValuePaise, 65000);
      expect(portfolio.totalUnrealizedPnlPaise, 5000);
      expect(portfolio.totalPnlPercent, closeTo(5000 / 60000 * 100, 0.000001));
      expect(
        portfolio.holdings['RELIANCE']!.unrealizedPnlPercent,
        closeTo(30, 0.000001),
      );
      expect(
        portfolio.holdings['TCS']!.unrealizedPnlPercent,
        closeTo(-2.5, 0.000001),
      );
    },
  );

  test(
    'sorting reacts to crossings only and ties are broken by symbol',
    () async {
      await buy('TCS', 1);
      await buy('RELIANCE', 1);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
      final updates = <List<String>>[];
      final stop = reaction((_) => portfolio.sortedSymbols, updates.add);
      addTearDown(stop.call);

      tick('RELIANCE', 11000);
      tick('TCS', 40100);
      expect(updates, isEmpty);
      tick('TCS', 42000);
      expect(updates, [
        ['TCS', 'RELIANCE'],
      ]);
      tick('TCS', 42100);
      expect(updates, hasLength(1));
      tick('RELIANCE', 12100);
      expect(updates.last, ['RELIANCE', 'TCS']);

      portfolio.selectSort(HoldingsSort.pnlAscending);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
      tick('RELIANCE', 12200);
      expect(portfolio.sortedSymbols, ['TCS', 'RELIANCE']);
      portfolio.selectSort(HoldingsSort.symbolAscending);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
      portfolio.selectSort(HoldingsSort.symbolDescending);
      expect(portfolio.sortedSymbols, ['TCS', 'RELIANCE']);
      portfolio.selectSort(HoldingsSort.valueAscending);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
      tick('RELIANCE', 43000);
      expect(portfolio.sortedSymbols, ['TCS', 'RELIANCE']);
      portfolio.selectSort(HoldingsSort.valueDescending);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
      tick('TCS', 43000);
      expect(portfolio.sortedSymbols, ['RELIANCE', 'TCS']);
    },
  );

  test('empty portfolio has zero valuation, P&L, and percentage', () {
    expect(portfolio.walletBalancePaise, TradingRepository.initialBalancePaise);
    expect(portfolio.holdingsCount, 0);
    expect(portfolio.totalInvestedPaise, 0);
    expect(portfolio.totalCurrentValuePaise, 0);
    expect(portfolio.totalUnrealizedPnlPaise, 0);
    expect(portfolio.totalPnlPercent, 0);
    expect(portfolio.sortedSymbols, isEmpty);
  });

  test(
    'restore waits for shared quotes before valuing saved holdings',
    () async {
      await buy('TCS', 2);
      final localMarket = MarketStore();
      final restored = TradingRepository(storage, localMarket);
      final restoredPortfolio = PortfolioStore(restored, localMarket);
      addTearDown(restoredPortfolio.dispose);
      await restored.initialize();

      expect(restoredPortfolio.holdingsCount, 1);
      expect(restoredPortfolio.totalInvestedPaise, 80000);
      expect(restoredPortfolio.totalCurrentValuePaise, isNull);
      expect(restoredPortfolio.totalPnlPercent, isNull);
      localMarket.registerStocks(stocks);
      expect(
        restoredPortfolio.holdings['TCS']!.quote,
        same(localMarket.quotes['TCS']),
      );
      expect(restoredPortfolio.totalCurrentValuePaise, 80000);
    },
  );

  test('a failed write leaves holdings unchanged', () async {
    await buy('TCS', 1);
    storage.failWrites = true;
    await expectLater(buy('TCS', 2), throwsA(isA<StorageException>()));
    expect(portfolio.holdings['TCS']!.quantity, 1);
    expect(portfolio.totalInvestedPaise, 40000);
  });
}

class _Storage implements LocalStorage {
  String? _value;
  bool failWrites = false;

  @override
  Future<String?> read(String key) async => _value;

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw const StorageException('Write failed.');
    _value = value;
  }

  @override
  Future<void> remove(String key) async => _value = null;
}

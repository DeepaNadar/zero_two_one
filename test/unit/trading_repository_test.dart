import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/errors/app_exception.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/data/models/order_model.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/repositories/trading_repository.dart';
import 'package:zero_two_one/data/services/trading_limits.dart';
import 'package:zero_two_one/stores/market/market_store.dart';

void main() {
  const symbol = 'RELIANCE';
  const seedBalance = TradingRepository.initialBalancePaise;
  final timestamp = DateTime.utc(2026, 12, 10, 10, 12, 30);
  late _TradingStorage storage;
  late MarketStore market;
  late TradingRepository repository;
  late int sequence;

  setUp(() async {
    storage = _TradingStorage();
    market = MarketStore()
      ..registerStocks(const [
        Stock(
          symbol: symbol,
          companyName: 'Reliance Industries',
          exchange: 'NSE',
          initialPricePaise: 12509,
          previousClosePaise: 12400,
        ),
      ]);
    sequence = 0;
    repository = TradingRepository(storage, market, now: () => timestamp);
    await repository.initialize();
  });

  void quote(int paise) => market.applyTick(
    PriceTick(
      symbol: symbol,
      pricePaise: paise,
      timestamp: timestamp,
      sequence: ++sequence,
    ),
  );

  Future<OrderModel> buy(int quantity) => repository.placeMarketOrder(
    symbol: symbol,
    side: OrderSide.buy,
    quantity: quantity,
  );

  Future<OrderModel> sell(int quantity) => repository.placeMarketOrder(
    symbol: symbol,
    side: OrderSide.sell,
    quantity: quantity,
  );

  Matcher rejects(String fragment) => throwsA(
    isA<ValidationException>().having(
      (error) => error.message,
      'message',
      contains(fragment),
    ),
  );

  test(
    'first launch seeds one wallet and the first buy creates an executed order',
    () async {
      expect(repository.state!.wallet.balancePaise, seedBalance);
      expect(storage.writes, 1);
      final order = await buy(2);
      final state = repository.state!;
      expect(order.id, isNotEmpty);
      expect(order.symbol, symbol);
      expect(order.side, OrderSide.buy);
      expect(order.quantity, 2);
      expect(order.executionPricePaise, 12509);
      expect(order.executedValuePaise, 25018);
      expect(order.executedAt, timestamp);
      expect(order.status, OrderStatus.executed);
      expect(state.wallet.balancePaise, seedBalance - 25018);
      expect(state.holdings[symbol]!.quantity, 2);
      expect(state.holdings[symbol]!.averagePurchasePricePaise, 12509);
      expect(state.orders.single, same(order));
    },
  );

  test('multiple buys use exact paise and weighted average', () async {
    final first = await buy(2);
    quote(13507);
    final second = await buy(3);
    final holding = repository.state!.holdings[symbol]!;
    expect(holding.quantity, 5);
    expect(holding.costBasisPaise, 65539);
    expect(holding.averagePurchasePricePaise, 13108);
    expect(second.id, isNot(first.id));
    expect(second.executedValuePaise, 40521);
  });

  test('a buy can spend the exact balance down to zero', () async {
    quote(seedBalance ~/ 2);
    await buy(2);
    expect(repository.state!.wallet.balancePaise, 0);
    final state = repository.state;
    await expectLater(buy(1), rejects('Insufficient wallet balance'));
    expect(repository.state, same(state));
  });

  test('insufficient balance leaves the snapshot unchanged', () async {
    final state = repository.state;
    await expectLater(buy(10000), rejects('Insufficient wallet balance'));
    expect(repository.state, same(state));
    expect(storage.writes, 1);
  });

  test(
    'partial sell credits captured proceeds and reduces the basis',
    () async {
      await buy(5);
      quote(15003);
      final order = await sell(2);
      expect(order.side, OrderSide.sell);
      expect(order.executedValuePaise, 30006);
      expect(
        repository.state!.wallet.balancePaise,
        seedBalance - 62545 + 30006,
      );
      final holding = repository.state!.holdings[symbol]!;
      expect(holding.quantity, 3);
      expect(holding.costBasisPaise, 37527);
    },
  );

  test(
    'partial sell rounding retains the fractional cost basis in the position',
    () async {
      quote(10001);
      await buy(2);
      quote(10002);
      await buy(1);
      expect(repository.state!.holdings[symbol]!.costBasisPaise, 30004);
      await sell(1);
      expect(repository.state!.holdings[symbol]!.costBasisPaise, 20003);
      expect(
        repository.state!.holdings[symbol]!.averagePurchasePricePaise,
        10002,
      );
      await sell(1);
      expect(repository.state!.holdings[symbol]!.costBasisPaise, 10002);
    },
  );

  test(
    'full sell removes the holding and overselling never changes state',
    () async {
      await expectLater(sell(1), rejects('Insufficient holdings'));
      await buy(3);
      final bought = repository.state;
      await expectLater(sell(4), rejects('Insufficient holdings'));
      expect(repository.state, same(bought));
      quote(13000);
      await sell(3);
      expect(repository.state!.holdings, isEmpty);
      expect(
        repository.state!.wallet.balancePaise,
        seedBalance + (13000 - 12509) * 3,
      );
    },
  );

  test(
    'rejects invalid quantities, symbols, missing quotes, and oversized values',
    () async {
      for (final quantity in [0, -1, TradingLimits.maxOrderQuantity + 1]) {
        await expectLater(buy(quantity), rejects('whole quantity'));
      }
      await expectLater(
        repository.placeMarketOrder(
          symbol: 'INVALID',
          side: OrderSide.buy,
          quantity: 1,
        ),
        rejects('stock is unavailable'),
      );
      await expectLater(
        repository.placeMarketOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 1,
        ),
        rejects('Market price is unavailable'),
      );
      quote(TradingLimits.maxPaise);
      await expectLater(buy(2), rejects('Order value is too large'));
      expect(repository.state!.orders, isEmpty);
      expect(storage.writes, 1);
    },
  );

  test('rejects duplicate submissions until storage completes', () async {
    final gate = Completer<void>();
    storage.beforeWrite = () => gate.future;
    final pending = buy(1);
    await expectLater(buy(1), rejects('already in progress'));
    expect(repository.state!.orders, isEmpty);
    gate.complete();
    await pending;
    expect(repository.state!.orders, hasLength(1));
  });

  test('captures price once even if ticks arrive during the write', () async {
    final gate = Completer<void>();
    final writeStarted = Completer<void>();
    storage.beforeWrite = () {
      writeStarted.complete();
      return gate.future;
    };
    quote(12003);
    final pending = buy(3);
    await writeStarted.future;
    quote(16000);
    expect(repository.state!.wallet.balancePaise, seedBalance);
    gate.complete();
    final order = await pending;
    expect(order.executionPricePaise, 12003);
    expect(order.executedValuePaise, 36009);
    expect(repository.state!.holdings[symbol]!.costBasisPaise, 36009);
  });

  test(
    'storage failure does not publish a fill and permits a later retry',
    () async {
      final before = repository.state;
      final written = storage.value;
      storage.beforeWrite = () async => throw StateError('write failed');
      await expectLater(buy(1), throwsA(isA<StorageException>()));
      expect(repository.state, same(before));
      expect(storage.value, written);
      storage.beforeWrite = null;
      await buy(1);
      expect(repository.state!.orders, hasLength(1));
    },
  );

  test(
    'restart restores wallet, holdings and ordered history without reseeding',
    () async {
      final first = await buy(3);
      quote(14001);
      final second = await sell(1);
      final writes = storage.writes;
      final restored = TradingRepository(storage, market);
      final current = await restored.initialize();
      expect(storage.writes, writes);
      expect(current.wallet.balancePaise, seedBalance - 37527 + 14001);
      expect(current.holdings[symbol]!.quantity, 2);
      expect(current.holdings[symbol]!.costBasisPaise, 25018);
      expect(current.orders.map((order) => order.id), [first.id, second.id]);
      expect(current.orders.last.executedValuePaise, 14001);
      expect(current.orders.first.executedAt, timestamp);
      expect((await restored.initialize()).orders, hasLength(2));
    },
  );

  test('unreadable snapshots require an explicit reset', () async {
    storage.value = '{';
    final restored = TradingRepository(storage, market);
    await expectLater(restored.initialize(), throwsA(isA<StorageException>()));
    expect(restored.state, isNull);
    expect(storage.value, '{');
    expect(storage.writes, 1);
    final reset = await restored.resetDemo();
    expect(reset.wallet.balancePaise, seedBalance);
    expect(reset.holdings, isEmpty);
    expect(reset.orders, isEmpty);
    expect(storage.writes, 2);
  });
}

class _TradingStorage implements LocalStorage {
  String? value;
  int writes = 0;
  Future<void> Function()? beforeWrite;

  @override
  Future<String?> read(String key) async => value;

  @override
  Future<void> write(String key, String encoded) async {
    await beforeWrite?.call();
    writes++;
    value = encoded;
  }

  @override
  Future<void> remove(String key) async => value = null;
}

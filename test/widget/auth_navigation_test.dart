import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zero_two_one/app.dart';
import 'package:zero_two_one/app/routes/app_routes.dart';
import 'package:zero_two_one/core/constants/app_constants.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/core/utils/indian_formatters.dart';
import 'package:zero_two_one/data/models/order_model.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/repositories/mock_auth_repository.dart';
import 'package:zero_two_one/data/repositories/market_repository.dart';
import 'package:zero_two_one/data/repositories/trading_repository.dart';
import 'package:zero_two_one/data/repositories/watchlist_repository.dart';
import 'package:zero_two_one/data/services/market_feed/market_feed.dart';
import 'package:zero_two_one/modules/portfolio/widgets/holding_row.dart';
import 'package:zero_two_one/modules/watchlist/controllers/watchlist_controller.dart';
import 'package:zero_two_one/shared/widgets/stock_quote_row.dart';
import 'package:zero_two_one/stores/market/market_store.dart';
import 'package:zero_two_one/stores/portfolio/portfolio_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MemoryStorage storage;
  late ByteData fixture;
  const secure = FlutterSecureStorage();

  setUpAll(() async {
    fixture = await rootBundle.load(AppConstants.stockFixture);
  });

  setUp(() {
    storage = _MemoryStorage();
    FlutterSecureStorage.setMockInitialValues({});
  });
  tearDown(Get.reset);

  Future<void> launch(WidgetTester tester) async {
    rootBundle.evict(AppConstants.stockFixture);
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (message) async =>
          const StringCodec().decodeMessage(message) ==
              AppConstants.stockFixture
          ? fixture
          : null,
    );
    Get.put<LocalStorage>(storage, permanent: true);
    Get.put(MockAuthRepository(storage, secure), permanent: true);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> passwordLogin(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'trader');
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
  }

  Future<void> enterMpin(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tap(tester, find.widgetWithText(OutlinedButton, digit));
    }
  }

  Future<void> signOut(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Profile and settings'));
    await tap(tester, find.widgetWithText(ListTile, 'Sign out'));
    await tap(tester, find.widgetWithText(TextButton, 'Sign out'));
  }

  testWidgets('Login, MPIN setup, session restore, sign-out and fallback', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 540);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await launch(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
    expect(find.text('Enter your username.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    await tap(tester, find.byTooltip('Show password'));
    expect(find.byTooltip('Hide password'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();

    await passwordLogin(tester, 'wrong');
    expect(find.text('Username or password is incorrect.'), findsOneWidget);
    await passwordLogin(tester, 'Trader@123');
    expect(find.text('Set up MPIN'), findsOneWidget);
    await enterMpin(tester, '1234');
    expect(find.text('Confirm MPIN'), findsOneWidget);
    await enterMpin(tester, '1235');
    expect(
      find.text('MPINs did not match. Choose your MPIN again.'),
      findsOneWidget,
    );
    await enterMpin(tester, '0123');
    await enterMpin(tester, '0123');
    expect(Get.currentRoute, AppRoutes.dashboard);

    await closeApp(tester);
    expect(Get.isRegistered<PortfolioStore>(), isFalse);
    expect(Get.isRegistered<TradingRepository>(), isFalse);
    Get.reset();
    await launch(tester);
    expect(Get.currentRoute, AppRoutes.dashboard);

    await signOut(tester);
    expect(find.text('Enter MPIN'), findsOneWidget);
    await enterMpin(tester, '9999');
    expect(find.text('Incorrect MPIN. Try again.'), findsOneWidget);
    await enterMpin(tester, '0123');
    expect(Get.currentRoute, AppRoutes.dashboard);
    await signOut(tester);
    await tap(tester, find.text('Use password instead'));
    await passwordLogin(tester, 'Trader@123');
    expect(Get.currentRoute, AppRoutes.dashboard);
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });

  testWidgets(
    'Dashboard retains internal selections across Watchlist and Market',
    (tester) async {
      await MockAuthRepository(storage, secure).startSession();
      await launch(tester);
      Get.find<MarketRepository>().pause();
      await tester.pumpAndSettle();

      final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(
        nav.destinations.cast<NavigationDestination>().map(
          (item) => item.label,
        ),
        ['Watchlist', 'Market', 'Portfolio', 'Orders'],
      );
      Finder destination(String label) =>
          find.widgetWithText(NavigationDestination, label);
      await tap(tester, destination('Portfolio'));
      await tap(tester, find.widgetWithText(Tab, 'Holdings'));
      expect(find.text('No holdings').hitTestable(), findsOneWidget);
      await tap(tester, destination('Orders'));
      await tap(tester, find.widgetWithText(Tab, 'Executed'));
      expect(find.text('No executed orders').hitTestable(), findsOneWidget);
      await tap(tester, destination('Market'));
      expect(find.text('Simulation paused').hitTestable(), findsOneWidget);
      await tap(tester, destination('Portfolio'));
      expect(find.text('No holdings').hitTestable(), findsOneWidget);
      await tap(tester, destination('Orders'));
      expect(find.text('No executed orders').hitTestable(), findsOneWidget);
      await tap(tester, destination('Watchlist'));
      expect(find.text('No scrips yet').hitTestable(), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets('Manages watchlists, picks scrips and discards an edit', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await MockAuthRepository(storage, secure).startSession();
    await launch(tester);
    Get.find<MarketRepository>().pause();
    await tester.pumpAndSettle();

    await tap(tester, find.byTooltip('Manage watchlists'));
    await tap(tester, find.byTooltip('Rename Watchlist 1'));
    await tester.enterText(find.byType(TextFormField), 'Core');
    await tap(tester, find.widgetWithText(FilledButton, 'Rename'));
    await tap(tester, find.text('Create watchlist'));
    await tester.enterText(find.byType(TextFormField), 'Swing');
    await tap(tester, find.widgetWithText(FilledButton, 'Create'));
    tester
        .widget<ReorderableListView>(find.byType(ReorderableListView))
        .onReorder(1, 0);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Done'));
    final saved = Get.find<WatchlistController>();
    expect(saved.lists.map((list) => list.name), ['Swing', 'Core']);
    expect(saved.active!.name, 'Core');

    await tap(tester, find.text('Search and add scrips'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    await tester.enterText(search, 'Reliance Industries');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Select RELIANCE'));
    await tester.enterText(search, 'does not match');
    await tester.pumpAndSettle();
    expect(find.text('No matching stocks'), findsOneWidget);
    await tester.enterText(search, 'TCS');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Select TCS'));
    expect(find.text('2 selected'), findsOneWidget);
    await tap(tester, find.text('Add selected scrips'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(saved.active!.symbols, ['RELIANCE', 'TCS']);
    expect(find.text('2 scrips').hitTestable(), findsOneWidget);

    await tap(tester, find.text('Edit').hitTestable());
    await tap(tester, find.text('Add scrips'));
    expect(find.text('Added'), findsNWidgets(2));
    Get.back<void>();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Remove RELIANCE'));
    await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
    expect(find.text('Discard changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'));
    expect(saved.active!.symbols, ['RELIANCE', 'TCS']);

    await tap(tester, find.byTooltip('Manage watchlists'));
    await tap(tester, find.byTooltip('Delete Core'));
    await tap(tester, find.widgetWithText(TextButton, 'Delete'));
    await tap(tester, find.text('Done'));
    expect(saved.active!.name, 'Swing');
    expect(tester.takeException(), isNull);
    await closeApp(tester);
    Get.reset();
    await launch(tester);
    expect(Get.find<WatchlistController>().lists.single.name, 'Swing');
    await closeApp(tester);
  });

  testWidgets(
    'Reordered rows keep the correct quote shared across watchlists and Market',
    (tester) async {
      await MockAuthRepository(storage, secure).startSession();
      final repository = WatchlistRepository(storage);
      await repository.save([
        repository.create('Core').copyWith(symbols: ['RELIANCE', 'TCS']),
        repository.create('Swing').copyWith(symbols: ['TCS']),
      ]);
      await launch(tester);
      Get.find<MarketRepository>().pause();
      await tester.pumpAndSettle();
      final store = Get.find<MarketStore>();
      final tcs = store.quotes['TCS']!;
      final reliance = store.quotes['RELIANCE']!;

      Finder row(String symbol) => find
          .byWidgetPredicate(
            (widget) =>
                widget is StockQuoteRow && widget.key == ValueKey(symbol),
          )
          .hitTestable();
      StockQuoteRow quoteRow(String symbol) =>
          tester.widget<StockQuoteRow>(row(symbol));
      final oldElement = tester.element(row('TCS'));
      await tap(tester, find.text('Edit').hitTestable());
      final handles = find.byType(ReorderableDragStartListener);
      final rowDistance =
          tester.getCenter(handles.last).dy -
          tester.getCenter(handles.first).dy;
      final drag = await tester.startGesture(tester.getCenter(handles.last));
      await drag.moveBy(const Offset(0, -25));
      await tester.pump(const Duration(milliseconds: 200));
      await drag.moveBy(Offset(0, 26 - rowDistance));
      await tester.pump(const Duration(milliseconds: 200));
      await drag.up();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save changes'));
      expect(
        tester.getTopLeft(row('TCS')).dy,
        lessThan(tester.getTopLeft(row('RELIANCE')).dy),
      );
      expect(tester.element(row('TCS')), same(oldElement));
      expect(quoteRow('TCS').quote, same(tcs));
      expect(quoteRow('RELIANCE').quote, same(reliance));

      void tick(int price) => store.applyTick(
        PriceTick(
          symbol: 'TCS',
          pricePaise: price,
          sequence: tcs.sequence + 1,
          timestamp: DateTime.utc(2026),
        ),
      );
      Finder price(int paise) => find.descendant(
        of: row('TCS'),
        matching: find.text(IndianFormatters.currency(paise)),
      );
      double flashAlpha() {
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: row('TCS'),
                        matching: find.byWidgetPredicate(
                          (widget) =>
                              widget is DecoratedBox &&
                              widget.decoration is BoxDecoration &&
                              (widget.decoration as BoxDecoration)
                                      .borderRadius ==
                                  BorderRadius.circular(4),
                        ),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        return decoration.color!.a;
      }

      final next = tcs.ltpPaise + 100;
      tick(next);
      await tester.pump();
      expect(price(next), findsOneWidget);
      expect(flashAlpha(), greaterThan(0));
      await tester.pump(const Duration(milliseconds: 100));
      expect(flashAlpha(), 0);
      tick(next + 100);
      await tester.pump();
      expect(flashAlpha(), greaterThan(0));
      await tester.pumpAndSettle();

      await tap(tester, find.text('Swing').hitTestable());
      expect(quoteRow('TCS').quote, same(tcs));
      expect(price(next + 100), findsOneWidget);
      await tap(tester, find.widgetWithText(NavigationDestination, 'Market'));
      expect(quoteRow('TCS').quote, same(tcs));
      await tap(
        tester,
        find.byTooltip('Add RELIANCE to watchlist').hitTestable(),
      );
      await tap(tester, find.widgetWithText(ListTile, 'Swing'));
      await tap(
        tester,
        find.widgetWithText(NavigationDestination, 'Watchlist'),
      );
      expect(quoteRow('RELIANCE').quote, same(reliance));
      await tap(tester, find.text('RELIANCE').hitTestable());
      expect(Get.currentRoute, AppRoutes.orderTicket);
      expect(find.text('RELIANCE').hitTestable(), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets(
    'Ticket reacts to price and quantity, then confirms the saved fill and opens holdings',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await MockAuthRepository(storage, secure).startSession();
      await launch(tester);
      Get.find<MarketRepository>().pause();
      await tap(tester, find.widgetWithText(NavigationDestination, 'Market'));
      await tap(tester, find.text('RELIANCE').hitTestable());
      expect(find.text('Reliance Industries'), findsOneWidget);
      expect(find.text('₹10,00,000.00'), findsOneWidget);

      final trading = Get.find<TradingRepository>();
      final market = Get.find<MarketStore>();
      final quote = market.quotes['RELIANCE']!;
      void tick(int paise) => market.applyTick(
        PriceTick(
          symbol: 'RELIANCE',
          pricePaise: paise,
          timestamp: DateTime.utc(2026),
          sequence: quote.sequence + 1,
        ),
      );

      final quantity = find.byType(TextField);
      await tester.ensureVisible(quantity);
      await tester.showKeyboard(quantity);
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        quantity,
        80,
        scrollable: find.byType(Scrollable).first,
      );
      for (final (input, error) in [
        ('', 'Enter a quantity.'),
        ('0', 'Enter a positive whole-number quantity.'),
        ('-1', 'Enter a positive whole-number quantity.'),
        ('1.5', 'Enter a positive whole-number quantity.'),
        ('1000001', 'Maximum order quantity is 10,00,000.'),
      ]) {
        await tester.enterText(quantity, input);
        await tester.pumpAndSettle();
        expect(find.text(error), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.enterText(quantity, '1000000');
      await tap(tester, find.widgetWithText(FilledButton, 'Place buy order'));
      expect(find.text('Insufficient wallet balance.'), findsOneWidget);
      expect(trading.state!.orders, isEmpty);

      await tester.enterText(quantity, '1');
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Increase quantity'));
      expect(tester.widget<TextField>(quantity).controller!.text, '2');
      tick(13777);
      await tester.pumpAndSettle();
      expect(find.text('₹137.77'), findsOneWidget);
      expect(find.text('₹275.54'), findsOneWidget);

      final gate = Completer<void>();
      storage.beforeWrite = () => gate.future;
      await tester.tap(find.widgetWithText(FilledButton, 'Place buy order'));
      await tester.pump();
      expect(Get.currentRoute, AppRoutes.orderTicket);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(trading.state!.orders, isEmpty);
      tick(19999);
      await tester.pump();
      gate.complete();
      storage.beforeWrite = null;
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.orderConfirmation);
      expect(find.text('Order executed'), findsOneWidget);
      expect(find.text('₹137.77'), findsOneWidget);
      expect(find.text('₹275.54'), findsOneWidget);
      expect(find.text('₹199.99'), findsNothing);
      expect(find.text('₹9,99,724.46'), findsOneWidget);

      final details = find.text('View order details');
      await tester.scrollUntilVisible(
        details,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(tester, details);
      expect(Get.currentRoute, AppRoutes.orderDetails);
      expect(find.text(trading.state!.orders.single.id), findsOneWidget);
      Get.back<void>();
      await tester.pumpAndSettle();
      await tap(tester, find.text('View holdings'));
      expect(Get.currentRoute, AppRoutes.dashboard);
      await tap(
        tester,
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is HoldingRow && widget.holding.symbol == 'RELIANCE',
            )
            .hitTestable(),
      );
      await tap(tester, find.text('Sell'));
      expect(find.text('2 shares'), findsOneWidget);
      await tester.enterText(quantity, '3');
      await tap(tester, find.widgetWithText(FilledButton, 'Place sell order'));
      expect(
        find.text('Insufficient holdings for this sell order.'),
        findsOneWidget,
      );
      await tester.enterText(quantity, '2');
      await tap(tester, find.widgetWithText(FilledButton, 'Place sell order'));
      expect(find.text('Order executed'), findsOneWidget);
      expect(trading.state!.holdings, isEmpty);
      expect(trading.state!.orders, hasLength(2));
      expect(tester.takeException(), isNull);
      await closeApp(tester);
    },
  );

  testWidgets(
    'Holdings update values without rebuilding the list until the order changes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await MockAuthRepository(storage, secure).startSession();
      await launch(tester);
      Get.find<MarketRepository>().pause();
      final market = Get.find<MarketStore>();
      final trading = Get.find<TradingRepository>();
      void tick(String symbol, int price) => market.applyTick(
        PriceTick(
          symbol: symbol,
          pricePaise: price,
          timestamp: DateTime.utc(2026),
          sequence: market.quotes[symbol]!.sequence + 1,
        ),
      );
      tick('RELIANCE', 10000);
      tick('TCS', 40000);
      await trading.placeMarketOrder(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 2,
      );
      await trading.placeMarketOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 1,
      );

      await tap(
        tester,
        find.widgetWithText(NavigationDestination, 'Portfolio'),
      );
      expect(
        find.text('Current portfolio value').hitTestable(),
        findsOneWidget,
      );
      expect(
        find.text('Available wallet balance').hitTestable(),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(Tab, 'Holdings'));

      Finder row(String symbol) => find.byWidgetPredicate(
        (widget) => widget is HoldingRow && widget.key == ValueKey(symbol),
      );
      SliverChildDelegate delegate() => tester
          .widget<SliverList>(
            find
                .ancestor(
                  of: row('RELIANCE'),
                  matching: find.byType(SliverList),
                )
                .first,
          )
          .delegate;
      final original = delegate();
      final tcsElement = tester.element(row('TCS'));
      final tcsLtp = tester.widget<Text>(find.text('LTP ₹400.00'));
      expect(
        tester.getTopLeft(row('RELIANCE')).dy,
        lessThan(tester.getTopLeft(row('TCS')).dy),
      );
      tick('RELIANCE', 11000);
      await tester.pumpAndSettle();
      expect(find.text('LTP ₹110.00'), findsOneWidget);
      expect(find.text('+₹20.00').hitTestable(), findsOneWidget);
      expect(delegate(), same(original));
      expect(tester.widget<Text>(find.text('LTP ₹400.00')), same(tcsLtp));

      tick('TCS', 45000);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(row('TCS')).dy,
        lessThan(tester.getTopLeft(row('RELIANCE')).dy),
      );
      expect(tester.element(row('TCS')), same(tcsElement));
      expect(delegate(), isNot(same(original)));

      await tap(tester, find.byType(DropdownButton<HoldingsSort>));
      await tap(tester, find.text('Symbol A to Z').last);
      expect(
        tester.getTopLeft(row('RELIANCE')).dy,
        lessThan(tester.getTopLeft(row('TCS')).dy),
      );
      await closeApp(tester);
    },
  );

  testWidgets(
    'Executed history groups saved fills by date and keeps execution prices after market ticks',
    (tester) async {
      await MockAuthRepository(storage, secure).startSession();
      final seedMarket = MarketStore()
        ..registerStocks(const [
          Stock(
            symbol: 'RELIANCE',
            companyName: 'Reliance Industries',
            exchange: 'NSE',
            initialPricePaise: 10000,
            previousClosePaise: 10000,
          ),
        ]);
      var date = DateTime(2026, 12, 8, 10);
      final seed = TradingRepository(storage, seedMarket, now: () => date);
      final first = await seed.placeMarketOrder(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 4,
      );
      date = DateTime(2026, 12, 10, 10);
      final second = await seed.placeMarketOrder(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 1,
      );
      date = date.add(const Duration(minutes: 1));
      seedMarket.applyTick(
        PriceTick(
          symbol: 'RELIANCE',
          pricePaise: 11700,
          timestamp: date,
          sequence: 1,
        ),
      );
      final latest = await seed.placeMarketOrder(
        symbol: 'RELIANCE',
        side: OrderSide.sell,
        quantity: 2,
      );
      await launch(tester);
      Get.find<MarketRepository>().pause();
      await tap(tester, find.widgetWithText(NavigationDestination, 'Orders'));
      expect(find.text('No pending orders').hitTestable(), findsOneWidget);
      await tap(tester, find.widgetWithText(Tab, 'Executed'));

      expect(find.text('08 Dec 2026').hitTestable(), findsOneWidget);
      expect(find.text('10 Dec 2026').hitTestable(), findsOneWidget);
      Finder order(OrderModel order) =>
          find.byKey(ValueKey(order.id)).hitTestable();
      expect(
        tester.getTopLeft(order(latest)).dy,
        lessThan(tester.getTopLeft(order(second)).dy),
      );
      expect(
        tester.getTopLeft(order(second)).dy,
        lessThan(tester.getTopLeft(order(first)).dy),
      );
      final latestElement = tester.element(order(latest));
      final market = Get.find<MarketStore>();
      final quote = market.quotes['RELIANCE']!;
      market.applyTick(
        PriceTick(
          symbol: 'RELIANCE',
          pricePaise: 20050,
          timestamp: date,
          sequence: quote.sequence + 1,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: order(latest), matching: find.text('₹117.00')),
        findsOneWidget,
      );
      expect(tester.element(order(latest)), same(latestElement));
      await tap(tester, order(latest));
      expect(Get.currentRoute, AppRoutes.orderDetails);
      expect(find.text('₹117.00'), findsOneWidget);
      expect(find.text('₹234.00'), findsOneWidget);
      expect(find.text('Executed'), findsOneWidget);
      expect(find.text(latest.id), findsOneWidget);

      await closeApp(tester);
      Get.reset();
      await launch(tester);
      Get.find<MarketRepository>().pause();
      await tap(tester, find.widgetWithText(NavigationDestination, 'Orders'));
      await tap(tester, find.widgetWithText(Tab, 'Executed'));
      expect(
        find.descendant(of: order(latest), matching: find.text('₹117.00')),
        findsOneWidget,
      );
      await closeApp(tester);
    },
  );

  testWidgets('Market settings control the same feed across navigation', (
    tester,
  ) async {
    await MockAuthRepository(storage, secure).startSession();
    await launch(tester);
    final store = Get.find<MarketStore>();
    expect(store.status, MarketStatus.running, reason: store.error);
    final quote = store.quotes['RELIANCE']!;
    await tap(tester, find.byTooltip('Profile and settings'));
    expect(find.text('Market Simulation'), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('10 ticks/sec'), findsOneWidget);

    await tap(tester, find.widgetWithText(TextButton, 'Pause'));
    final pausedAt = quote.sequence;
    expect(find.text('Paused'), findsOneWidget);

    await tap(tester, find.byType(DropdownButton<MarketTickRate>));
    await tap(tester, find.text('Stress · 5/sec per stock').last);
    expect(find.text('50 ticks/sec'), findsOneWidget);
    expect(quote.sequence, pausedAt);

    await tap(tester, find.widgetWithText(TextButton, 'Resume'));
    Get.back<void>();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(Get.currentRoute, AppRoutes.dashboard);
    expect(Get.find<MarketStore>().quotes['RELIANCE'], same(quote));
    expect(quote.sequence, greaterThan(pausedAt));
    await closeApp(tester);
    expect(store.status, MarketStatus.disposed);
  });
}

class _MemoryStorage implements LocalStorage {
  final _values = <String, String>{};
  Future<void> Function()? beforeWrite;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    await beforeWrite?.call();
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

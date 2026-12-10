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
import 'package:zero_two_one/core/theme/app_colors.dart';
import 'package:zero_two_one/shared/widgets/stock_price_gradient.dart';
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

  Future<void> enterMpin(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tester.ensureVisible(find.widgetWithText(TextButton, digit));
      await tester.tap(find.widgetWithText(TextButton, digit));
      await tester.pumpAndSettle();
    }
  }

  Future<void> launch(WidgetTester tester, {bool unlock = false}) async {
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
    final auth = Get.put(MockAuthRepository(storage, secure), permanent: true);
    if (unlock && !await auth.hasMpin()) await auth.saveMpin('0123');
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    if (unlock) await enterMpin(tester, '0123');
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

  Future<void> signOut(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Profile and settings'));
    await tap(tester, find.widgetWithText(ListTile, 'Sign out'));
    await tap(tester, find.widgetWithText(TextButton, 'Sign out'));
  }

  testWidgets('Login, MPIN setup, cold launch lock, sign-out and fallback', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 540);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await launch(tester);
    expect(find.text('Zero2One'), findsOneWidget);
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
    expect(Get.currentRoute, AppRoutes.auth);
    expect(find.text('Enter MPIN'), findsOneWidget);
    expect(await Get.find<MockAuthRepository>().hasSession(), isTrue);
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
    'Dashboard opens Holdings and Order Book directly with four destinations',
    (tester) async {
      await launch(tester, unlock: true);
      Get.find<MarketRepository>().pause();
      await tester.pumpAndSettle();

      final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(
        nav.destinations.cast<NavigationDestination>().map(
          (item) => item.label,
        ),
        ['Watchlist', 'Market', 'Holdings', 'Orders'],
      );
      Finder destination(String label) =>
          find.widgetWithText(NavigationDestination, label);
      await tap(tester, destination('Holdings'));
      expect(find.text('No holdings').hitTestable(), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      await tap(tester, destination('Orders'));
      expect(find.text('Order Book').hitTestable(), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('No executed orders').hitTestable(), findsOneWidget);
      await tap(tester, destination('Market'));
      expect(find.text('Simulation paused').hitTestable(), findsOneWidget);
      await tap(tester, destination('Holdings'));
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
    await launch(tester, unlock: true);
    Get.find<MarketRepository>().pause();
    await tester.pumpAndSettle();

    await tap(tester, find.byTooltip('Manage watchlists'));
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Done')),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(OutlinedButton, 'Create watchlist'),
      findsOneWidget,
    );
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
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Select scrips to add'),
          )
          .onPressed,
      isNull,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    final search = find.byType(TextField);
    await tester.enterText(search, 'Reliance Industries');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Select RELIANCE'));
    expect(find.text('Add 1 selected scrip'), findsOneWidget);
    await tester.enterText(search, 'does not match');
    await tester.pumpAndSettle();
    expect(find.text('No matching stocks'), findsOneWidget);
    await tester.enterText(search, 'TCS');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Select TCS'));
    await tap(tester, find.text('Add 2 selected scrips'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(saved.active!.symbols, ['RELIANCE', 'TCS']);
    expect(find.text('2 scrips').hitTestable(), findsOneWidget);

    await tap(tester, find.text('Edit').hitTestable());
    expect(find.widgetWithText(FilledButton, 'Save changes'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Add scrips'), findsOneWidget);
    expect(find.text('NSE').hitTestable(), findsNWidgets(2));
    await tap(tester, find.text('Add scrips'));
    expect(find.text('Already added'), findsNWidgets(2));
    Get.back<void>();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Remove RELIANCE'));
    await tap(tester, find.byType(BackButton));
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
    await launch(tester, unlock: true);
    expect(Get.find<WatchlistController>().lists.single.name, 'Swing');
    await closeApp(tester);
  });

  testWidgets(
    'Reordered rows keep the correct quote shared across watchlists and Market',
    (tester) async {
      final repository = WatchlistRepository(storage);
      await repository.save([
        repository.create('Core').copyWith(symbols: ['RELIANCE', 'TCS']),
        repository.create('Swing').copyWith(symbols: ['TCS']),
      ]);
      await launch(tester, unlock: true);
      final market = Get.find<MarketRepository>();
      await tester.pumpAndSettle();
      final store = Get.find<MarketStore>();
      final tcs = store.quotes['TCS']!;
      final reliance = store.quotes['RELIANCE']!;
      await tester.pump(const Duration(seconds: 1));
      final beforeReorder = {
        for (final quote in store.quotes.values)
          quote.stock.symbol: quote.sequence,
      };
      expect(beforeReorder.values, everyElement(greaterThan(0)));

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

      expect(market.store, same(store));
      expect(store.status, MarketStatus.running);
      await tester.pump(const Duration(seconds: 1));
      for (final entry in store.quotes.entries) {
        expect(entry.value.sequence, greaterThan(beforeReorder[entry.key]!));
      }
      market.pause();
      await tester.pumpAndSettle();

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
        matching: find.text(
          IndianFormatters.currency(paise, showCurrencySymbol: false),
        ),
      );
      Color? ltpColor(int paise) =>
          tester.widget<Text>(price(paise)).style?.color;

      final next = tcs.ltpPaise + 100;
      tick(next);
      await tester.pump();
      expect(price(next), findsOneWidget);
      expect(ltpColor(next), AppColors.textPrimary);
      final divider = find.descendant(
        of: row('TCS'),
        matching: find.byType(Divider),
      );
      expect(tester.widget<Divider>(divider).color, isNull);
      tick(next + 100);
      await tester.pump();
      expect(ltpColor(next + 100), AppColors.textPrimary);
      expect(tester.widget<Divider>(divider).color, isNull);
      await tester.pumpAndSettle();

      await tap(tester, find.text('Swing').hitTestable());
      expect(quoteRow('TCS').quote, same(tcs));
      expect(price(next + 100), findsOneWidget);
      TextStyle? rowStyle(String text) => tester
          .widget<Text>(
            find.descendant(of: row('TCS'), matching: find.text(text)),
          )
          .style;
      final symbolStyle = rowStyle('TCS');
      final exchangeStyle = rowStyle('NSE');
      final priceStyle = tester.widget<Text>(price(next + 100)).style;
      await tap(tester, find.widgetWithText(NavigationDestination, 'Market'));
      expect(quoteRow('TCS').quote, same(tcs));
      expect(rowStyle('TCS'), symbolStyle);
      expect(rowStyle('NSE'), exchangeStyle);
      expect(tester.widget<Text>(price(next + 100)).style, priceStyle);
      await tap(
        tester,
        find.byTooltip('Add RELIANCE to watchlist').hitTestable(),
      );
      await tap(tester, find.widgetWithText(ListTile, 'Swing'));
      Finder bookmark(String symbol) =>
          find.descendant(of: row(symbol), matching: find.byType(IconButton));
      expect(
        tester.widget<IconButton>(bookmark('RELIANCE')).isSelected,
        isTrue,
      );
      expect(tester.widget<IconButton>(bookmark('INFY')).isSelected, isFalse);
      expect(
        find.descendant(
          of: bookmark('INFY'),
          matching: find.byIcon(Icons.bookmark_border_rounded),
        ),
        findsOneWidget,
      );
      await tap(tester, bookmark('INFY'));
      await tap(tester, find.widgetWithText(ListTile, 'Swing'));
      expect(tester.widget<IconButton>(bookmark('INFY')).isSelected, isTrue);
      expect(
        find.descendant(
          of: bookmark('INFY'),
          matching: find.byIcon(Icons.bookmark_rounded),
        ),
        findsOneWidget,
      );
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
      await launch(tester, unlock: true);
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
      expect(find.text('Estimated cost').hitTestable(), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'Place buy order').hitTestable(),
        findsOneWidget,
      );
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
      await tester.pumpAndSettle();
      expect(find.text('Insufficient wallet balance.'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(trading.state!.orders, isEmpty);

      await tester.enterText(quantity, '1');
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Increase quantity'));
      expect(tester.widget<TextField>(quantity).controller!.text, '2');
      tick(13777);
      await tester.pumpAndSettle();
      expect(find.text('137.77'), findsOneWidget);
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
      expect(find.text('Holding: 2'), findsOneWidget);
      await tester.enterText(quantity, '3');
      await tester.pumpAndSettle();
      expect(
        find.text('Insufficient holdings for this sell order.'),
        findsOneWidget,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.enterText(quantity, '2');
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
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
      await launch(tester, unlock: true);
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

      await tap(tester, find.widgetWithText(NavigationDestination, 'Holdings'));
      expect(find.text('Current value').hitTestable(), findsOneWidget);
      expect(find.text('Total invested').hitTestable(), findsOneWidget);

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
      final tcsLtp = tester.widget<Text>(find.text('LTP 400.00'));
      expect(
        tester.getTopLeft(row('RELIANCE')).dy,
        lessThan(tester.getTopLeft(row('TCS')).dy),
      );
      tick('RELIANCE', 11000);
      await tester.pumpAndSettle();
      expect(find.text('LTP 110.00'), findsOneWidget);
      expect(
        find.descendant(of: row('RELIANCE'), matching: find.text('+20.00')),
        findsOneWidget,
      );
      expect(delegate(), same(original));
      expect(tester.widget<Text>(find.text('LTP 400.00')), same(tcsLtp));

      tick('TCS', 45000);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(row('TCS')).dy,
        lessThan(tester.getTopLeft(row('RELIANCE')).dy),
      );
      expect(tester.element(row('TCS')), same(tcsElement));
      expect(delegate(), isNot(same(original)));

      await tap(tester, find.text('Sort: P&L'));
      expect(find.text('Sort holdings by'), findsOneWidget);
      expect(
        tester
            .widget<ListTile>(find.widgetWithText(ListTile, 'P&L high to low'))
            .selected,
        isTrue,
      );
      await tap(tester, find.widgetWithText(ListTile, 'Symbol A to Z'));
      expect(find.text('Sort holdings by'), findsNothing);
      expect(find.text('Sort: Symbol'), findsOneWidget);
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
      await launch(tester, unlock: true);
      Get.find<MarketRepository>().pause();
      await tap(tester, find.widgetWithText(NavigationDestination, 'Orders'));
      expect(find.text('No pending orders').hitTestable(), findsNothing);

      expect(find.text('08 Dec 2026').hitTestable(), findsOneWidget);
      expect(find.text('10 Dec 2026').hitTestable(), findsOneWidget);
      Finder order(OrderModel order) =>
          find.byKey(ValueKey(order.id)).hitTestable();
      await tap(tester, find.widgetWithText(ChoiceChip, 'Buy'));
      expect(order(latest), findsNothing);
      expect(order(first), findsOneWidget);
      await tap(tester, find.widgetWithText(ChoiceChip, 'Sell'));
      expect(order(latest), findsOneWidget);
      expect(order(first), findsNothing);
      await tap(tester, find.widgetWithText(ChoiceChip, 'All'));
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
        find.descendant(of: order(latest), matching: find.text('2 × 117.00')),
        findsOneWidget,
      );
      expect(tester.element(order(latest)), same(latestElement));
      await tap(tester, order(latest));
      expect(Get.currentRoute, AppRoutes.orderDetails);
      expect(find.text('₹117.00'), findsOneWidget);
      expect(find.text('₹234.00'), findsOneWidget);
      expect(find.text('Sell · Executed'), findsOneWidget);
      expect(find.text(latest.id), findsOneWidget);

      await closeApp(tester);
      Get.reset();
      await launch(tester, unlock: true);
      Get.find<MarketRepository>().pause();
      await tap(tester, find.widgetWithText(NavigationDestination, 'Orders'));
      expect(
        find.descendant(of: order(latest), matching: find.text('2 × 117.00')),
        findsOneWidget,
      );
      await closeApp(tester);
    },
  );

  testWidgets('Profile reset requires confirmation and clears trading data', (
    tester,
  ) async {
    await launch(tester, unlock: true);
    final trading = Get.find<TradingRepository>();
    await trading.placeMarketOrder(
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 1,
    );
    final before = trading.state;
    await tap(tester, find.byTooltip('Profile and settings'));

    final reset = find.widgetWithText(ListTile, 'Reset demo trading data');
    await tap(tester, reset);
    await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
    expect(trading.state, same(before));

    await tap(tester, reset);
    await tap(tester, find.widgetWithText(TextButton, 'Reset trading data'));
    expect(trading.state!.holdings, isEmpty);
    expect(trading.state!.orders, isEmpty);
    expect(
      trading.state!.wallet.balancePaise,
      TradingRepository.initialBalancePaise,
    );
    expect(find.text('Demo trading data reset'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Latest tick flashes only its stock row and fades', (
    tester,
  ) async {
    final watchlists = WatchlistRepository(storage);
    await watchlists.save([
      watchlists.create('Core').copyWith(symbols: ['RELIANCE', 'TCS']),
    ]);
    await launch(tester, unlock: true);
    Get.find<MarketRepository>().pause();
    await tester.pumpAndSettle();

    LinearGradient gradient(String symbol) {
      final row = find.byKey(ValueKey(symbol)).hitTestable();
      final decoration = find.descendant(
        of: find.descendant(of: row, matching: find.byType(StockPriceGradient)),
        matching: find.byType(DecoratedBox),
      );
      return (tester.widget<DecoratedBox>(decoration).decoration
                  as BoxDecoration)
              .gradient!
          as LinearGradient;
    }

    final market = Get.find<MarketStore>();
    final quote = market.quotes['RELIANCE']!;
    final close = quote.stock.previousClosePaise;
    Future<void> price(int paise) async {
      market.applyTick(
        PriceTick(
          symbol: 'RELIANCE',
          pricePaise: paise,
          timestamp: DateTime.utc(2026),
          sequence: quote.sequence + 1,
        ),
      );
      await tester.pump();
    }

    Color edge() => gradient('RELIANCE').colors.first;
    expect(edge().a, 0);
    await price(quote.ltpPaise);
    expect(edge().a, 0);
    final first = quote.ltpPaise > close ? quote.ltpPaise + 200 : close + 200;
    await price(first);
    expect(edge(), AppColors.positive.withValues(alpha: .14));
    expect(gradient('RELIANCE').begin, Alignment.centerRight);
    expect(gradient('RELIANCE').end, Alignment.centerLeft);
    expect(gradient('RELIANCE').stops, [0, .30]);
    expect(gradient('RELIANCE').colors.last.a, 0);
    expect(gradient('TCS').colors.first.a, 0);

    await tester.pump(const Duration(milliseconds: 100));
    final fading = edge().a;
    expect(fading, allOf(greaterThan(0), lessThan(.14)));
    await price(first);
    expect(edge().a, fading);
    await price(first + 100);
    expect(edge(), AppColors.positive.withValues(alpha: .14));
    await price(first + 50);
    expect(edge(), AppColors.negative.withValues(alpha: .14));
    final ltp = find.text(
      IndianFormatters.currency(first + 50, showCurrencySymbol: false),
    );
    expect(
      tester.widget<Text>(ltp.hitTestable()).style?.color,
      AppColors.textPrimary,
    );
    final dayChange = find.text(
      '${IndianFormatters.currency(quote.changePaise, showPositiveSign: true, showCurrencySymbol: false)} '
      '(${IndianFormatters.percentage(quote.changePercent, showPositiveSign: true)})',
    );
    expect(
      tester.widget<Text>(dayChange.hitTestable()).style?.color,
      AppColors.positive,
    );
    await tester.pump(const Duration(milliseconds: 275));
    expect(edge().a, 0);

    await tap(tester, find.widgetWithText(NavigationDestination, 'Market'));
    expect(edge().a, 0);
    await price(first + 200);
    expect(edge(), AppColors.positive.withValues(alpha: .14));
    expect(gradient('TCS').colors.first.a, 0);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Profile and settings'));
    expect(find.text('Appearance'), findsNothing);
    expect(find.text('Price movement gradient'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('Market settings control the same feed across navigation', (
    tester,
  ) async {
    await launch(tester, unlock: true);
    final store = Get.find<MarketStore>();
    expect(store.status, MarketStatus.running, reason: store.error);
    final quote = store.quotes['RELIANCE']!;
    await tap(tester, find.byTooltip('Profile and settings'));
    expect(find.text('Market simulation'), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('10 ticks/sec'), findsOneWidget);

    await tap(tester, find.widgetWithText(TextButton, 'Pause'));
    final pausedAt = quote.sequence;
    expect(find.text('Paused'), findsOneWidget);

    await tap(tester, find.widgetWithText(TextButton, 'Stress'));
    expect(store.rate, MarketTickRate.stress);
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

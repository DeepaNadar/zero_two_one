import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zero_two_one/app.dart';
import 'package:zero_two_one/app/routes/app_routes.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';
import 'package:zero_two_one/data/repositories/mock_auth_repository.dart';

void main() {
  late _MemoryStorage storage;
  const secure = FlutterSecureStorage();

  setUp(() {
    storage = _MemoryStorage();
    FlutterSecureStorage.setMockInitialValues({});
  });
  tearDown(Get.reset);

  Future<void> launch(WidgetTester tester) async {
    Get.put(MockAuthRepository(storage, secure), permanent: true);
    await tester.pumpWidget(const MyApp());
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

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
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
  });

  testWidgets(
    'Dashboard retains internal selections and exposes watchlist actions',
    (tester) async {
      await MockAuthRepository(storage, secure).startSession();
      await launch(tester);

      final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(
        nav.destinations.cast<NavigationDestination>().map(
          (item) => item.label,
        ),
        ['Watchlist', 'Market', 'Portfolio', 'Orders'],
      );
      await tap(tester, find.text('Search or add scrips'));
      expect(
        find.textContaining('Scrip search will be available'),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.textContaining('Scrip search will be available')),
      ).pop();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Watchlist 2'));
      await tap(tester, find.byTooltip('Edit active watchlist'));
      expect(find.text('Edit Watchlist 2'), findsOneWidget);
      Navigator.of(tester.element(find.text('Edit Watchlist 2'))).pop();
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Manage all watchlists'));
      expect(find.text('Manage watchlists'), findsOneWidget);
      Navigator.of(tester.element(find.text('Manage watchlists'))).pop();
      await tester.pumpAndSettle();

      Finder destination(String label) =>
          find.widgetWithText(NavigationDestination, label);
      await tap(tester, destination('Portfolio'));
      await tap(tester, find.text('Holdings'));
      expect(find.text('No holdings').hitTestable(), findsOneWidget);
      await tap(tester, destination('Orders'));
      await tap(tester, find.text('Executed'));
      expect(find.text('No executed orders').hitTestable(), findsOneWidget);
      await tap(tester, destination('Market'));
      expect(find.text('Market quotes').hitTestable(), findsOneWidget);
      await tap(tester, destination('Portfolio'));
      expect(find.text('No holdings').hitTestable(), findsOneWidget);
      await tap(tester, destination('Orders'));
      expect(find.text('No executed orders').hitTestable(), findsOneWidget);
      await tap(tester, destination('Watchlist'));
      await tap(tester, find.byTooltip('Edit active watchlist'));
      expect(find.text('Edit Watchlist 2'), findsOneWidget);
    },
  );
}

class _MemoryStorage implements LocalStorage {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

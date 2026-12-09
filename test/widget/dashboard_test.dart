// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zero_two_one/app.dart';
import 'package:zero_two_one/app/routes/app_routes.dart';
import 'package:zero_two_one/core/constants/app_constants.dart';
import 'package:zero_two_one/core/storage/local_storage.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    addTearDown(Get.reset);
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.dashboard);
    expect(Get.isPrepared<LocalStorage>(), isTrue);
    final fixture = await tester.runAsync(
      () => rootBundle.loadString(AppConstants.stockFixture),
    );
    expect(fixture, isNotEmpty);

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}

# Manual QA checklist

Use an Android emulator or device with a clean app install or a disposable existing demo account. Enter the public demo credentials from the [README](../README.md). Pick a temporary four-digit MPIN. Use the supplied tests for corruption and failure scenarios so you can verify those paths without editing app data on a device.

## Sign-in and navigation

- [ ] On a first launch, an empty form and an incorrect password show inline feedback. The password visibility control works.
- [ ] Sign in, enter an MPIN, and try a mismatched confirmation. Then enter matching digits and confirm that the dashboard opens.
- [ ] Sign out. Try an incorrect MPIN, then unlock correctly. Sign out again and verify **Use password instead**.
- [ ] Confirm the four destinations, in order: Watchlist, Market, Holdings, Orders. Open Profile through the app bar. Go back and check that the active destination and relevant scroll position stay in place.
- [ ] Check a narrow mobile screen and larger text. Verify that the keyboard leaves form actions reachable, text stays readable, and tappable controls remain accessible.

## Watchlists and Market

- [ ] Create and rename multiple watchlists. Use **Manage watchlists** to reorder lists, save with **Done**, and verify the horizontal tab order.
- [ ] Search both a company name and a symbol, then test an unmatched search. Multi-select and add scrips. Confirm that existing scrips are disabled in the picker.
- [ ] In **Edit watchlist**, add, remove, and reorder scrips. Back out once and discard the draft, then repeat and save. Verify that the watchlist shows the saved row order.
- [ ] Delete the active list and verify selection moves to a remaining list. With a disposable set of lists, delete the final list and confirm the create action is still available.
- [ ] Verify all ten NSE symbols appear in Market. Add a stock using its bookmark, choose a list, and confirm the filled bookmark and duplicate protection.
- [ ] Watch LTP and daily change update. Confirm the brief right-edge tick cue, steady black LTP, and fixed row geometry. While paused, compare the same quote in Market, Watchlist, and an order ticket.
- [ ] Navigate and reorder a watchlist while the feed runs. Confirm live values keep advancing and sorting or reordering does not restart the feed.
- [ ] In Profile, check Normal, Fast, Stress, and Extreme show targets of 10, 20, 50, and 100 ticks/sec. Pause, confirm quotes stop, change the rate, then resume and confirm prices continue from their existing values.

## Orders and holdings

- [ ] Tap a stock from each of Watchlist, Market, and Holdings. Each order ticket opens with the correct symbol and live LTP. Check both quantity step controls and the live estimate.
- [ ] Try empty, zero, negative, fractional, and over-limit quantities. On Buy, enter a valid whole quantity that exceeds the wallet. Verify inline feedback and that funds and order history remain untouched.
- [ ] Place a valid Buy. Check the execution price and exact order value in confirmation, the reduced wallet, and the position in Holdings. Repeat a Buy for the same symbol and check its weighted average.
- [ ] Verify quantity, average cost, LTP, current value, per-position P&L, and aggregate P&L. When the market moves, verify the saved cost basis stays constant.
- [ ] Check all six Holdings sort settings. When positions cross in P&L or current value, verify the affected rows reorder. Confirm symbol ordering stays alphabetical regardless of price ticks.
- [ ] Attempt to sell more shares than held. Then place a partial sell and confirm the remaining quantity and credited proceeds. Sell the remaining shares and verify the position disappears.
- [ ] Open Order Book and test All, Buy, and Sell. Check reverse chronological date groups, tap a fill, and confirm that its execution details stay fixed after more market ticks. With no saved orders, verify the empty state. Immediate market execution leaves no pending orders.
- [ ] For price capture during submission, overlap protection, storage-write failure, paise precision, and partial-sell rounding, run the deterministic trading tests below.

## Restart and reset

- [ ] Record watchlist order, scrip order, wallet balance, holdings, and the latest order ID. Force-stop the app and reopen it. Confirm the MPIN prompt appears, unlock, and compare the saved values. Live quotes start again from the bundled opening values.
- [ ] Cancel a demo trading reset and check that data stays intact. Confirm reset on a disposable account and verify the starting wallet, empty holdings, and empty order history. The watchlists and MPIN should still be available.
- [ ] Run the unit tests for malformed watchlist data, invalid stock fixtures, unreadable trading snapshots, and failed writes.

```sh
flutter test test/unit/trading_repository_test.dart
flutter test test/unit/watchlist_test.dart test/unit/mock_api_service_test.dart
flutter test test/widget/quote_isolation_test.dart test/widget/auth_navigation_test.dart
```

## Optional device profiling

On a physical device, run `flutter run --profile -d DEVICE_ID`. Open DevTools **Performance**, select Stress, and record 10 seconds each on Market and on populated Holdings. Repeat in Extreme. Compare the UI and raster times with the device refresh interval. In a separate recording, enable **Track widget builds** to check that ticks leave unrelated rows alone. Enhanced tracing can affect timing. [Flutter DevTools Performance view](https://docs.flutter.dev/tools/devtools/performance)

The Android harness runs the same screen-rate combinations with an isolated demo fixture.

```sh
flutter run --profile --no-resident -d DEVICE_ID -t tool/profile_market.dart
adb -s DEVICE_ID logcat -s flutter:I
```

After `021_NATIVE_STORAGE_READY_FOR_RESTART`, stop and launch the app without clearing its data.

```sh
adb -s DEVICE_ID shell am force-stop com.example.zero_two_one
adb -s DEVICE_ID shell am start -n com.example.zero_two_one/.MainActivity
```

Look for `021_NATIVE_STORAGE_RESTART_PASS`. Run `flutter run` with the default entry point to return to the normal demo app. Keep any recorded measurements associated with the exact device, build, and tick mode.

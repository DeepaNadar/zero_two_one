# Zero2One

A simulated Indian stock trading app built with Flutter.

```sh
flutter pub get
flutter run
```

## Demo access

Sign in with username `trader` and password `Trader@123`, then create and confirm a four-digit MPIN. A fresh launch asks for the saved MPIN even if the last session ended when the app was killed. Signing out ends that session and keeps the MPIN for the next login. Use the password fallback if you forget the MPIN.

Authentication is a local demo. The credentials are publicly visible and checked on the device. The MPIN is stored using the platform's secure storage. A saved session marker does not unlock a new app process. This flow provides no server-side verification or production account security.

## Market simulation

Open **Profile and settings** and scroll to **Market Simulation** to pause or resume the feed and change the tick rate. Normal, Fast, Stress, and Extreme target 10, 20, 50, and 100 ticks per second across the ten simulated stocks. Rate changes preserve current prices and take effect immediately while the feed is running.

## Navigation

- **Watchlist** manages saved scrips, and **Market** shows all ten simulated stocks.
- **Holdings** opens the live positions and aggregate invested value, current value, and unrealized P&L. Use **Sort** to change the order.
- **Orders** opens the Order Book, where completed market orders are grouped by date. Tap an order to view its execution details.

## Simulated trading

The local demo wallet starts at ₹10,00,000 when no trading snapshot exists. Signing in or out preserves the wallet, holdings, and executed orders. A market order uses the shared quote at submission, with a maximum of 10,00,000 whole shares per order. The simulation has no fees or taxes. The repository exposes an explicit demo reset that replaces all trading data.

Each holding keeps its exact remaining cost basis in paise. The displayed average rounds to the nearest paise, with halves rounded up. A partial sale allocates the sold cost basis by multiplying the current basis by the sold quantity and dividing by the quantity held, rounding down to whole paise. The rounding remainder stays in the holding. Selling the entire position removes its basis.

Wallet, holdings, and executed orders are stored together as one versioned JSON value in `SharedPreferencesAsync`. The app publishes a fill after the write returns successfully and preserves the prior in-memory snapshot if the write throws. This local preference store offers no guarantee that an acknowledged write survives an immediate crash or power loss. The demo assumes a single app instance writes the snapshot. An unreadable snapshot surfaces an error and is preserved until an explicit reset.

## Developer verification

Run the assignment checks from the project root.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```

For a manual performance check, connect a physical device and run `flutter run --profile -d DEVICE_ID`. Sign in, add scrips, and buy several different stocks. Open the DevTools link from Flutter, then open **Performance**. Select **Stress** in Market Simulation, return to Market, wait for the transition to settle, and record 10 seconds. Repeat for Holdings, and repeat both recordings with **Extreme**. Compare the UI and raster durations with the device’s refresh interval. In a separate diagnostic recording, enable **Track widget builds** to inspect row isolation. Enhanced tracing may affect frame timings. [Flutter DevTools Performance view](https://docs.flutter.dev/tools/devtools/performance)

For a repeatable Android check, run `flutter run --profile --no-resident -d DEVICE_ID -t tool/profile_market.dart`. The benchmark uses ten synthetic holdings and an in-memory demo session. It samples Market and Holdings after a two-second warm-up and prints tick counts, reported frame counts, and UI and raster p95 values. Android storage checks use separate preference keys and a separate secure-storage namespace.

```sh
adb -s DEVICE_ID logcat -s flutter:I
```

Wait for `021_NATIVE_STORAGE_READY_FOR_RESTART`, then restart the app process without clearing its data.

```sh
adb -s DEVICE_ID shell am force-stop com.example.zero_two_one
adb -s DEVICE_ID shell am start -n com.example.zero_two_one/.MainActivity
```

The second process checks saved ordering, holdings, wallet, fills, session, MPIN, sign-out, and an explicit trading reset. Look for `021_NATIVE_STORAGE_RESTART_PASS`. Run Flutter again with the default target to reinstall the normal demo entry point.

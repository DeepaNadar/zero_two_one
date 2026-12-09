# 021 Trading

A simulated Indian stock trading app built with Flutter.

```sh
flutter pub get
flutter run
```

## Demo access

Sign in with username `trader` and password `Trader@123`, then create and confirm a four-digit MPIN. An active demo session resumes after restarting the app. Signing out ends that session and keeps the MPIN for the next login. Use the password fallback if you forget the MPIN.

Authentication is a local demo. The credentials are publicly visible and checked on the device. The session is a local preference, and the MPIN is stored using the platform's secure storage. This flow provides no server-side verification or production account security.

## Market simulation

Open **Profile and settings** and scroll to **Market Simulation** to pause or resume the feed and change the tick rate. Normal, Fast, Stress, and Extreme target 10, 20, 50, and 100 ticks per second across the ten simulated stocks. Rate changes preserve current prices and take effect immediately while the feed is running.

## Simulated trading

The local demo wallet starts at ₹10,00,000 when no trading snapshot exists. Signing in or out preserves the wallet, holdings, and executed orders. A market order uses the shared quote at submission, with a maximum of 10,00,000 whole shares per order. The simulation has no fees or taxes. The repository exposes an explicit demo reset that replaces all trading data.

Each holding keeps its exact remaining cost basis in paise. The displayed average rounds to the nearest paise, with halves rounded up. A partial sale allocates the sold cost basis by multiplying the current basis by the sold quantity and dividing by the quantity held, rounding down to whole paise. The rounding remainder stays in the holding. Selling the entire position removes its basis.

Wallet, holdings, and executed orders are stored together as one versioned JSON value in `SharedPreferencesAsync`. The app publishes a fill after the write returns successfully and preserves the prior in-memory snapshot if the write throws. This local preference store offers no guarantee that an acknowledged write survives an immediate crash or power loss. The demo assumes a single app instance writes the snapshot. An unreadable snapshot surfaces an error and is preserved until an explicit reset.

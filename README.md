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

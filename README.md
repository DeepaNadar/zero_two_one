# 021 Trading

A simulated Indian stock trading app built with Flutter.

```sh
flutter pub get
flutter run
```

## Demo access

Sign in with username `trader` and password `Trader@123`, then create and confirm a four-digit MPIN. An active demo session resumes after restarting the app. Signing out ends that session and keeps the MPIN for the next login. Use the password fallback if you forget the MPIN.

Authentication is a local demo. The credentials are publicly visible and checked on the device. The session is a local preference, and the MPIN is stored using the platform's secure storage. This flow provides no server-side verification or production account security.

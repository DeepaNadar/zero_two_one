# Zero2One

Zero2One is a Flutter simulator for Indian equity trading. It combines live mock quotes, watchlists, market order tickets, holdings, and an order book in one app. All prices, funds, and orders are simulated. The app does not connect to a broker, execute real trades, or use real money.

## Features

| Area | What you can do |
| --- | --- |
| Watchlist | Create, rename, reorder, and delete lists. Search by company or symbol, add multiple scrips, remove them, and drag them into order. Each list prevents duplicates and restores its saved order. |
| Market | View all ten NSE scrips with live LTP and daily change. Bookmark a stock into a watchlist, or tap a quote to open its order ticket. |
| Trading | Place simulated market Buy and Sell orders from Watchlist, Market, or Holdings. The ticket shows live estimates and inline validation for quantity, funds, and available shares. |
| Holdings | Track quantity, average cost, LTP, current value, and unrealized P&L. Sort by P&L, symbol, or current value in either direction. P&L descending is the default. |
| Orders | Browse persisted executions grouped by date, filter by Buy or Sell, and open the saved details of each fill. |
| Profile | Pause or resume the market, change tick rate, confirm a demo trading reset, or sign out. |

The four bottom destinations are **Watchlist**, **Market**, **Holdings**, and **Orders**. Holdings opens directly. Pending orders are normally empty because market orders execute immediately, so Order Book opens directly to execution history. The app supports market orders only.

## Screenshots

These are Android captures from the running app. Prices and balances shown are demo values.

| Watchlist | Market | Add scrips |
| :---: | :---: | :---: |
| <img src="docs/screenshots/watchlist.png" width="230" alt="Watchlist with live stock quotes and daily changes"> | <img src="docs/screenshots/market.png" width="230" alt="Market with live NSE quotes and watchlist bookmarks"> | <img src="docs/screenshots/add-scrips.png" width="230" alt="Add scrips picker with two selections and disabled existing scrips"> |

| Buy order | Holdings | Order Book |
| :---: | :---: | :---: |
| <img src="docs/screenshots/buy-ticket.png" width="230" alt="Buy order ticket with live price, quantity, and estimated cost"> | <img src="docs/screenshots/holdings.png" width="230" alt="Holdings with invested value, current value, and live profit and loss"> | <img src="docs/screenshots/order-book.png" width="230" alt="Order Book with date groups and All, Buy, and Sell filters"> |

## Prerequisites

- Flutter stable with Dart **3.11.3 or later in the Dart 3 series**, as declared in [pubspec.yaml](pubspec.yaml).
- For Android, a configured Android SDK and a connected Android device or running emulator. The project uses Java 17 compatibility.
- For iOS, macOS with Xcode and an iOS simulator or configured device. The project includes an iOS target. Final runtime verification was on Android.
- Use `flutter doctor` and `flutter devices` to check your installation and target.

## Run locally

From the repository root, with a device or emulator available, run:

```sh
flutter pub get
flutter run
```

The app needs no backend, API keys, environment configuration, or code generation at startup.

## Demo login and MPIN

| Field | Value |
| --- | --- |
| Username | `trader` |
| Password | `Trader@123` |

Sign in, then create and confirm any four-digit MPIN. After a cold launch, unlock with that MPIN even if the previous session was active when the app was killed. **Use password instead** provides a fallback. Signing out keeps the enrolled MPIN and all saved watchlists and trading data.

## Technology stack

| Technology | Role |
| --- | --- |
| Flutter and null-safe Dart | Native mobile UI, forms, routing integration, and application runtime |
| GetX | Routing, dependency injection, screen state, and user actions |
| MobX and `flutter_mobx` | Per-symbol observable quotes, portfolio computations, and narrowly scoped widgets |
| Dart `StreamController` and `Timer` | In-process mock WebSocket feed |
| `SharedPreferencesAsync` | Versioned local snapshots and preferences |
| `flutter_secure_storage` | Platform-backed storage for the enrolled demo MPIN |
| `intl` and bundled Inter | Indian number grouping, timestamps, and tabular financial typography |
| `flutter_test` and `fake_async` | Widget tests and deterministic timing tests |

## Project structure

```text
lib/
  app.dart, main.dart  # App entry and composition
  app/                 # Shared bindings and route declarations
  core/                # Theme, storage interfaces, formatting, validation
  data/                # Models, repositories, mock API and feed services
  stores/              # Market quotes, holdings and portfolio computations
  modules/             # Auth, dashboard, watchlist, market, portfolio,
                       # order book, order ticket and settings
  shared/widgets/      # Reusable UI, quote rows and scoped observers
assets/
  mock/                # Initial NSE stock data
  fonts/               # Offline font assets and license
test/
  unit/                # Parsing, feed, persistence and financial calculations
  widget/              # Navigation, forms, live updates and quote layout
tool/                  # Optional Android profiling and storage checks
docs/                  # Screenshots, manual QA and recording script
```

## Architecture

### GetX and MobX

GetX coordinates slower application events such as opening a route, changing the selected watchlist, editing a quantity, or submitting an order. Controllers use repositories for persistence and transactions. MobX handles prices and derived financial values that change at market frequency. This keeps quote ticks out of GetX screen state.

The app-level binding registers one market repository and store for the app lifetime. The trading repository validates and persists orders, then publishes the committed snapshot for the portfolio and order book. A holding store keeps a reference to the corresponding quote store, so execution estimates, Watchlist, Market, and Holdings all read the same live price.

### Mock REST and WebSocket

The [stock fixture](assets/mock/stocks.json) supplies the initial catalog, previous closes, and opening prices as a simulated REST response. The app loads and validates it from local assets. The ten NSE symbols are RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, and AXISBANK.

The mock WebSocket is a broadcast Dart stream. One timer gives each symbol a randomized tick time within each rate window. Several symbols can tick together, and the same symbol can tick twice in sequence. The window schedule gives each symbol a turn under normal scheduling. Prices move up or down in bounded integer-paise steps and stay positive. Tests inject a seeded random generator. Long scheduling stalls skip stale windows to avoid replaying a backlog.

### Single source of prices and scoped rebuilds

The market repository routes ticks by symbol to one existing `StockQuoteStore` per stock. Navigation and watchlist reordering leave the feed running. Quote values observe their own symbol, and only the affected row's right-edge gradient flashes on a changed tick. LTP stays dark and the daily-change figures retain their own color. The gradient fades without changing row dimensions.

Holdings update through the shared quotes, and the sort order updates when positions cross under the selected sort. Stable keys preserve row identity. Inactive dashboard pages release quote widget observations until visible again. Executed order prices come from saved fills.

## Market simulation controls

Open the profile icon and find **Market simulation**. Use **Pause** or **Resume**, or select a rate. Changing the rate preserves current quotes.

| Mode | Target ticks/sec per stock | Target ticks/sec across 10 stocks |
| --- | ---: | ---: |
| Normal | 1 | 10 |
| Fast | 2 | 20 |
| Stress | 5 | 50 |
| Extreme | 10 | 100 |

These are configured targets. Real-time delivery depends on device scheduling.

## Money and cost basis

Wallet balances, execution prices, order values, and remaining cost basis use integer paise. Display formatting uses Indian digit grouping. Percentages are derived for display. The demo wallet starts at **₹10,00,000**. Orders accept 1 to **10,00,000** whole shares, subject to available funds or holdings and the supported value range.

At submission, the repository captures the latest LTP once, validates against that price, and executes at the same price. A buy deducts the full value from the wallet and adds it to the holding's cost basis. The weighted average is **remaining cost basis ÷ quantity**. The displayed average rounds to the nearest paise, with halves rounded up.

A sell credits the wallet with the proceeds. For a partial sell, the sold basis is **floor(current basis × sold quantity ÷ quantity held)**. Any rounding remainder stays with the holding. Closing the position removes its remaining basis. Unrealized P&L is current value minus remaining basis. Aggregate P&L percentage uses total invested basis as the denominator.

## Persistence

- Watchlists are stored with stable IDs, names, list order, and scrip order.
- Wallet, holdings, and executed orders are written together as one versioned JSON snapshot in `SharedPreferencesAsync`. A fill is published after the write succeeds. A failed write preserves the previous in-memory state, and overlapping submissions are rejected.
- The MPIN lives in platform secure storage. A persisted session marker cannot unlock a fresh process.
- A profile reset requires confirmation. It resets the wallet, holdings, and executed orders. Live quotes are in memory and restart from the bundled data when the process restarts.

## Verification

The submission check used Flutter 3.41.5 and Dart 3.11.3. Formatting and analysis were clean, and all 55 Flutter tests passed.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```

Tests cover mock parsing and all tick rates, symbol-specific quote updates, watchlist editing and restoration, execution-price capture, weighted cost basis, partial and full sells, insufficient funds, overselling, duplicate submissions, persistence failures, reactive sorting, and the UI flows. See the [manual QA checklist](docs/manual-qa.md) for device steps, including stress-mode and cold-relaunch checks.

The required MobX parts, [market_store.g.dart](lib/stores/market/market_store.g.dart) and [stock_quote_store.g.dart](lib/stores/market/stock_quote_store.g.dart), are checked in. If you change an annotated store during development, regenerate its part with `dart run build_runner build --delete-conflicting-outputs`.

## Known limitations and assumptions

- The login uses public demo credentials and local validation. It has no server-side authentication, account recovery, or production security.
- There is one local demo account and one writer for stored trading data. A preference write that completes successfully may still be lost after an immediate crash or power failure. An unreadable trading snapshot requires an explicit demo reset.
- The local simulation uses market orders only. It models no broker connectivity, real order routing, brokerage, taxes, or fees. Quotes and tick timing are synthetic.
- Live quote timing and frame performance vary by device. The QA guide includes a profiling procedure, and this README makes no device frame-rate claims.

## Walkthrough video

A recorded walkthrough is pending. The [4-minute recording script](docs/walkthrough-script.md) covers login, MPIN, watchlist management, stress ticks, buying and selling, holdings, executed orders, and a cold restart.

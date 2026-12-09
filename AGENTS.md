# 021 Trading App

## Project objective

Build a production-quality simulated Indian stock trading application using Flutter stable. Reviewers must be able to run it with these commands.

```sh
flutter pub get
flutter run
```

The app must require no backend, API keys, environment configuration, or additional code generation steps.

## Technology decisions

- Use Flutter and Dart with null safety.
- Use GetX for navigation, dependency injection, API-related operations, screen-level state, and user-driven actions.
- Use MobX and `flutter_mobx` for high-frequency market data, live prices, reactive P&L, and portfolio calculations.
- Use Dart Streams and Timer to simulate a WebSocket feed.
- Load initial mock API responses from local JSON assets.
- Use `SharedPreferencesAsync` or an appropriate existing local persistence solution.
- Use secure local storage for mock MPIN authentication where supported.
- Use integer paise for monetary calculations.
- Organize the app into feature-based GetX modules with reusable UI components and centralized design tokens.
- Do not introduce Riverpod, Bloc, Provider, or another state management framework.

## Architecture rules

- Separate UI, controllers, repositories, services, models, and MobX stores.
- Keep complex trading calculations and persistence implementation out of GetX controllers.
- Make MobX the single reactive source of live market prices. Do not duplicate live prices in GetX observables.
- Create one independent `StockQuoteStore` per stock symbol. Share the same market data across all screens.
- Keep the market feed alive independently of screen navigation.
- Use stable identifiers for watchlists and stock symbols.
- Prefer constructor injection for repositories and services.
- Avoid unnecessary abstractions and overengineering.
- Do not create a real backend or WebSocket server.

## Mandatory stocks

Use exactly these 10 stocks throughout the application, with reasonable simulated starting prices and previous closing prices.

RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK.

## Application navigation

Provide four persistent bottom navigation destinations in this order.

1. Watchlist
2. Market
3. Portfolio
4. Orders

- Watchlist supports multiple horizontally scrollable watchlist tabs.
- Portfolio has two internal tabs named Portfolio and Holdings.
- Orders has two internal tabs named Pending and Executed.
- Authentication supports mock username/password login, first-time four-digit MPIN setup, returning-user MPIN login, sign-out, and password fallback.

## Mandatory functionality

### Watchlist

- Create, rename, delete, and reorder multiple watchlists.
- Add, remove, and reorder scrips within each watchlist. Prevent duplicate stocks within a watchlist.
- Persist watchlists and their ordering, including the order of their scrips.
- Display live LTP, absolute change, and percentage change.
- Open a pre-filled order ticket when a stock is tapped.

### Market

- Display all 10 stocks and continuously generate mock price ticks.
- Flash green or red according to the direction of the latest tick.
- Make the tick rate configurable and support at least 50 ticks per second overall.
- Update only affected price-dependent widgets.
- Maintain current prices when navigating between screens.

### Order ticket

- Provide a Buy/Sell selector and accept a positive integer quantity.
- Show live LTP and estimated order value.
- Validate wallet balance and holding quantity.
- Capture the latest LTP at submission and execute at that price.
- Prevent duplicate submissions and show validation failures inline.
- Persist wallet, holdings, and executed orders.
- Display order confirmation.

### Holdings

- Show symbol, quantity, average cost, LTP, current value, P&L amount, and P&L percentage.
- Update P&L live and show aggregate invested value, current value, and total P&L.
- Sort reactively by P&L, symbol, or current value. Default to P&L descending.
- Remove holdings when quantity reaches zero.
- Open a pre-filled order ticket when a holding is tapped.

### Order book

- Provide Pending and Executed tabs.
- Execute market orders immediately. The Pending tab normally shows an empty state.
- Show persisted order history in the Executed tab.
- Do not introduce artificial pending orders or limit orders.

## Financial correctness

- Store monetary values as integer paise. Do not use floating-point arithmetic for wallet balances, execution values, or invested amounts.
- Track holding quantity and total remaining cost basis. Derive average cost by dividing cost basis by quantity.
- Document and apply a rounding policy for partial sells.
- Credit sale proceeds to the wallet.
- Persist wallet, holdings, and orders together as a consistent transaction.
- Use the same captured price for validation and execution.
- Guard against invalid quantities, unknown symbols, insufficient funds, and missing market data.

## UI guidelines

Build a minimalist, modern, professional Indian trading terminal.

- Use a light theme, white surfaces, and neutral gray backgrounds.
- Use brand accent `#315BE8`, primary text `#17191C`, secondary text `#64748B`, positive green `#00875A`, and negative red `#D92D20`.
- Use thin dividers, compact financial rows, consistent typography, and tabular numerals.
- Avoid excessive cards, shadows, gradients, and decorative elements.
- Use standard Flutter widgets wherever possible.
- Handle safe areas, keyboard visibility, small screens, and text overflow.
- Maintain accessible touch targets and use Indian currency formatting.

## Development workflow

Implement the project in incremental phases. For each phase, follow these steps.

1. Inspect the existing implementation.
2. Briefly explain the implementation plan.
3. Modify only files relevant to the requested phase.
4. Reuse existing working code.
5. Run `dart format`, `flutter analyze`, and relevant tests.
6. Fix issues introduced by your changes.
7. Report files created or modified.
8. Report remaining limitations and unverified behavior.
9. Suggest a meaningful Git commit message.

Commit or push only when explicitly requested. Report tests as passed only after they execute successfully. Begin each future phase only when instructed.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/theme/app_colors.dart';
import 'package:zero_two_one/core/theme/app_theme.dart';
import 'package:zero_two_one/core/utils/indian_formatters.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/data/services/market_feed/market_feed.dart';
import 'package:zero_two_one/data/services/market_feed/mock_market_feed.dart';
import 'package:zero_two_one/data/services/mock_api_service.dart';
import 'package:zero_two_one/shared/widgets/stock_quote_row.dart';
import 'package:zero_two_one/shared/widgets/app_empty_state.dart';
import 'package:zero_two_one/shared/widgets/quote_list_header.dart';
import 'package:zero_two_one/stores/market/stock_quote_store.dart';

void main() {
  testWidgets(
    'quote controls meet Android tap guidance and normal text contrast',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();
      final stock = StockQuoteStore(
        const Stock(
          symbol: 'BHARTIARTL',
          companyName: 'Bharti Airtel',
          exchange: 'NSE',
          initialPricePaise: 199050,
          previousClosePaise: 193000,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: Column(
              children: [
                const QuoteListHeader(trailingWidth: 48),
                StockQuoteRow(
                  quote: stock,
                  subtitle: 'Bharti Airtel',
                  onTap: () {},
                  trailing: IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Add BHARTIARTL to watchlist',
                    onPressed: () {},
                  ),
                ),
                const Expanded(
                  child: AppEmptyState(
                    icon: Icons.bookmark_border,
                    title: 'No watchlists',
                    message: 'Create a watchlist to follow your scrips.',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      try {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      } finally {
        semantics.dispose();
      }
      final foreground = AppColors.textSecondaryOnBackground.computeLuminance();
      final background = AppColors.background.computeLuminance();
      expect(
        (background + .05) / (foreground + .05),
        greaterThanOrEqualTo(4.5),
      );
      final green = AppColors.positiveOnBackground.computeLuminance();
      expect((background + .05) / (green + .05), greaterThanOrEqualTo(4.5));
      expect(find.text('₹1,990.50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'only the affected row rebuilds and hidden rows release quote observation',
    (tester) async {
      StockQuoteStore quote(String symbol) => StockQuoteStore(
        Stock(
          symbol: symbol,
          companyName: symbol,
          exchange: 'NSE',
          initialPricePaise: 10000,
          previousClosePaise: 10000,
        ),
      );
      final tcs = quote('TCS');
      final itc = quote('ITC');
      final visible = ValueNotifier(true);
      addTearDown(visible.dispose);
      var sequence = 0;

      void tick(StockQuoteStore quote, int paise) => quote.applyTick(
        PriceTick(
          symbol: quote.stock.symbol,
          pricePaise: paise,
          timestamp: DateTime.utc(2026),
          sequence: ++sequence,
        ),
      );

      Finder price(String symbol, int paise) => find.descendant(
        of: find.byKey(ValueKey(symbol)),
        matching: find.text(IndianFormatters.currency(paise)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: visible,
              child: Column(
                children: [
                  StockQuoteRow(
                    key: const ValueKey('TCS'),
                    quote: tcs,
                    subtitle: 'NSE',
                  ),
                  StockQuoteRow(
                    key: const ValueKey('ITC'),
                    quote: itc,
                    subtitle: 'NSE',
                  ),
                ],
              ),
              builder: (context, active, child) =>
                  TickerMode(enabled: active, child: child!),
            ),
          ),
        ),
      );
      final unchanged = tester.widget<Text>(price('ITC', 10000));
      tick(tcs, 10100);
      await tester.pumpAndSettle();
      expect(price('TCS', 10100), findsOneWidget);
      expect(tester.widget<Text>(price('ITC', 10000)), same(unchanged));

      visible.value = false;
      await tester.pumpAndSettle();
      tick(tcs, 10200);
      await tester.pumpAndSettle();
      expect(tcs.ltpPaise, 10200);
      expect(price('TCS', 10100), findsOneWidget);
      expect(price('TCS', 10200), findsNothing);

      visible.value = true;
      await tester.pumpAndSettle();
      expect(price('TCS', 10200), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      tick(tcs, 10300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  for (final watchlist in [true, false]) {
    for (final rate in [MarketTickRate.stress, MarketTickRate.extreme]) {
      final ticksPerSecond = rate.totalFor(MockApiService.symbols.length);
      testWidgets(
        '${watchlist ? 'Watchlist' : 'Market'} quote geometry stays fixed at $ticksPerSecond ticks per second',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 1200);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final quotes = {
            for (final symbol in MockApiService.symbols)
              symbol: StockQuoteStore(
                Stock(
                  symbol: symbol,
                  companyName: symbol,
                  exchange: 'NSE',
                  initialPricePaise: 9999999,
                  previousClosePaise: 9900000,
                ),
              ),
          };
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: Scaffold(
                body: Column(
                  children: [
                    for (final quote in quotes.values)
                      StockQuoteRow(
                        key: ValueKey(quote.stock.symbol),
                        quote: quote,
                        subtitle: 'NSE',
                        watchlistStyle: true,
                        showTickGradient: true,
                        trailing: watchlist
                            ? null
                            : IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.bookmark_border_rounded),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          );

          Finder row(String symbol) => find.byKey(ValueKey(symbol));
          Finder text(String symbol, int index) => find
              .descendant(of: row(symbol), matching: find.byType(Text))
              .at(index);
          Finder divider(String symbol) =>
              find.descendant(of: row(symbol), matching: find.byType(Divider));
          Rect rect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;
          (double, double, double) lineGeometry(RenderBox box) {
            final bounds = rect(box);
            return (bounds.top, bounds.height, bounds.right);
          }

          final boxes = [
            for (final symbol in quotes.keys)
              (
                tester.renderObject<RenderBox>(row(symbol)),
                tester.renderObject<RenderBox>(text(symbol, 2)),
                tester.renderObject<RenderBox>(text(symbol, 3)),
                tester.renderObject<RenderBox>(divider(symbol)),
              ),
          ];
          (Rect, (double, double, double), (double, double, double), Rect)
          geometry((RenderBox, RenderBox, RenderBox, RenderBox) row) => (
            rect(row.$1),
            lineGeometry(row.$2),
            lineGeometry(row.$3),
            rect(row.$4),
          );
          final baseline = boxes.map(geometry).toList();

          final feed = MockMarketFeed(random: Random(21));
          var ticks = 0;
          final subscription = feed.ticks.listen((tick) {
            ticks++;
            quotes[tick.symbol]!.applyTick(tick);
          });
          try {
            feed.setRate(rate);
            feed.start([for (final quote in quotes.values) quote.stock]);
            for (var i = 0; i < ticksPerSecond; i++) {
              await tester.pump(Duration(milliseconds: 1000 ~/ ticksPerSecond));
              expect(boxes.map(geometry), orderedEquals(baseline));
            }
            expect(ticks, ticksPerSecond);
          } finally {
            unawaited(subscription.cancel());
            unawaited(feed.dispose());
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

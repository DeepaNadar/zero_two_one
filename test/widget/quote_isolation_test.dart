import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/theme/app_colors.dart';
import 'package:zero_two_one/core/theme/app_theme.dart';
import 'package:zero_two_one/core/utils/indian_formatters.dart';
import 'package:zero_two_one/data/models/price_tick.dart';
import 'package:zero_two_one/data/models/stock.dart';
import 'package:zero_two_one/shared/widgets/stock_quote_row.dart';
import 'package:zero_two_one/shared/widgets/app_empty_state.dart';
import 'package:zero_two_one/stores/market/stock_quote_store.dart';

void main() {
  testWidgets(
    'quote controls meet Android tap guidance and normal text contrast',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final stock = StockQuoteStore(
        const Stock(
          symbol: 'TCS',
          companyName: 'Tata Consultancy Services',
          exchange: 'NSE',
          initialPricePaise: 10100,
          previousClosePaise: 10000,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                StockQuoteRow(
                  quote: stock,
                  subtitle: 'NSE',
                  onTap: () {},
                  trailing: IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Add TCS to watchlist',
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
}

import 'package:flutter/material.dart';

import '../../stores/market/stock_quote_store.dart';

class KeyedStockList extends StatelessWidget {
  const KeyedStockList({
    super.key,
    required this.quotes,
    required this.rowBuilder,
    this.header,
  });

  final List<StockQuoteStore> quotes;
  final Widget? header;
  final Widget Function(BuildContext, StockQuoteStore, ValueKey<String>)
  rowBuilder;

  @override
  Widget build(BuildContext context) {
    final indices = {
      for (final (index, quote) in quotes.indexed) quote.stock.symbol: index,
    };
    return CustomScrollView(
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final quote = quotes[index];
              return rowBuilder(context, quote, ValueKey(quote.stock.symbol));
            },
            childCount: quotes.length,
            findChildIndexCallback: (key) =>
                key is ValueKey<String> ? indices[key.value] : null,
          ),
        ),
      ],
    );
  }
}

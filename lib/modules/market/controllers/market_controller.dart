import 'package:get/get.dart';
import 'package:mobx/mobx.dart';

import '../../../data/repositories/market_repository.dart';
import '../../../stores/market/stock_quote_store.dart';

class MarketController extends GetxController {
  MarketController(this.repository);

  static const catalog = 'catalog';
  static const search = 'search';

  final MarketRepository repository;
  late final ReactionDisposer _stopCatalogReaction;
  String _query = '';

  Iterable<StockQuoteStore> get matches =>
      matchingQuotes(repository.store.quotes.values, _query);

  void setQuery(String value) {
    _query = value;
    update([search]);
  }

  @override
  void onInit() {
    super.onInit();
    final store = repository.store;
    _stopCatalogReaction = reaction(
      (_) => (store.quotes, store.status, store.error),
      (_) => update([catalog]),
    );
  }

  @override
  void onClose() {
    _stopCatalogReaction();
    super.onClose();
  }
}

Iterable<StockQuoteStore> matchingQuotes(
  Iterable<StockQuoteStore> quotes,
  String query,
) {
  final input = query.trim().toLowerCase();
  return quotes.where((quote) {
    final stock = quote.stock;
    return stock.symbol.toLowerCase().contains(input) ||
        stock.companyName.toLowerCase().contains(input);
  });
}

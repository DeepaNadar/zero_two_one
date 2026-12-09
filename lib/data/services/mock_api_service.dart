import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../models/stock.dart';

final class MockApiService {
  const MockApiService(this._loadAsset);

  static const symbols = {
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  };

  final Future<String> Function(String) _loadAsset;

  Future<List<Stock>> loadStocks() async {
    final String source;
    try {
      source = await _loadAsset(AppConstants.stockFixture);
    } catch (_) {
      throw const FormatException('Could not load the mock stock asset.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      throw const FormatException(
        'The mock stock asset contains malformed JSON.',
      );
    }
    if (decoded is! List) {
      throw const FormatException('The mock stock asset must contain a list.');
    }

    final seen = <String>{};
    final stocks = <Stock>[];
    for (final (index, entry) in decoded.indexed) {
      if (entry is! Map<String, dynamic>) {
        throw FormatException('Expected a stock object at row ${index + 1}.');
      }
      final symbol = _text(entry, 'symbol', index);
      if (!symbols.contains(symbol)) {
        throw FormatException('Unknown stock symbol $symbol.');
      }
      if (!seen.add(symbol)) {
        throw FormatException('Duplicate stock symbol $symbol.');
      }
      stocks.add(
        Stock(
          symbol: symbol,
          companyName: _text(entry, 'companyName', index),
          exchange: _text(entry, 'exchange', index),
          initialPricePaise: _price(entry, 'initialPricePaise', index),
          previousClosePaise: _price(entry, 'previousClosePaise', index),
        ),
      );
    }
    if (seen.length != symbols.length) {
      throw FormatException(
        'Missing stocks: ${symbols.difference(seen).join(', ')}.',
      );
    }
    return List.unmodifiable(stocks);
  }

  String _text(Map<String, dynamic> json, String field, int index) {
    final value = json[field];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw FormatException(
      'Invalid or missing $field at stock row ${index + 1}.',
    );
  }

  int _price(Map<String, dynamic> json, String field, int index) {
    final value = json[field];
    if (value is int && value > 0) return value;
    throw FormatException(
      '$field must be positive integer paise at row ${index + 1}.',
    );
  }
}

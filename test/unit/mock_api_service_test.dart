import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/constants/app_constants.dart';
import 'package:zero_two_one/data/services/mock_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads the bundled ten-stock universe with positive paise prices',
    () async {
      final stocks = await MockApiService(rootBundle.loadString).loadStocks();

      expect(
        stocks.map((stock) => stock.symbol),
        unorderedEquals(MockApiService.symbols),
      );
      expect(stocks.first.companyName, 'Reliance Industries');
      expect(stocks.first.exchange, 'NSE');
      expect(stocks.first.initialPricePaise, 142530);
      expect(stocks.every((stock) => stock.previousClosePaise > 0), isTrue);
    },
  );

  Future<void> rejects(String source, String message) async {
    final service = MockApiService((path) async {
      expect(path, AppConstants.stockFixture);
      return source;
    });
    await expectLater(
      service.loadStocks(),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains(message),
        ),
      ),
    );
  }

  const row = {
    'symbol': 'RELIANCE',
    'companyName': 'Reliance Industries',
    'exchange': 'NSE',
    'initialPricePaise': 142530,
    'previousClosePaise': 141285,
  };

  test('rejects malformed JSON and invalid response shapes', () async {
    await rejects('[', 'malformed JSON');
    await rejects('{}', 'must contain a list');
    await rejects('[null]', 'Expected a stock object');
  });

  test('rejects missing, duplicate, and unknown stock metadata', () async {
    await rejects(
      jsonEncode([
        {...row, 'companyName': null},
      ]),
      'companyName',
    );
    await rejects(
      jsonEncode([
        {...row, 'exchange': ' '},
      ]),
      'exchange',
    );
    await rejects(jsonEncode([row, row]), 'Duplicate stock symbol');
    await rejects(
      jsonEncode([
        {...row, 'symbol': 'UNKNOWN'},
      ]),
      'Unknown stock symbol',
    );
    await rejects(jsonEncode([row]), 'Missing stocks');
  });

  test(
    'rejects missing, zero, negative, fractional, and string prices',
    () async {
      for (final value in [null, 0, -1, 5.25, '100']) {
        await rejects(
          jsonEncode([
            {...row, 'initialPricePaise': value},
          ]),
          'positive integer paise',
        );
        await rejects(
          jsonEncode([
            {...row, 'previousClosePaise': value},
          ]),
          'positive integer paise',
        );
      }
    },
  );
}

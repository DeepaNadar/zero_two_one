import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

abstract final class Money {
  static final _rupeeAmount = RegExp(r'^([+-]?)([0-9]+)(?:\.([0-9]{1,2}))?$');

  /// Parses an ungrouped rupee amount with up to two decimal places.
  static int parseRupeesToPaise(String input) {
    final match = _rupeeAmount.firstMatch(input.trim());
    if (match == null) {
      throw const ValidationException(
        'Enter an amount with up to two decimals.',
      );
    }

    final sign = match[1]!;
    final whole = match[2]!;
    final fraction = (match[3] ?? '').padRight(2, '0');
    final paise = int.tryParse('$sign$whole$fraction', radix: 10);
    if (paise == null) {
      throw const ValidationException('The amount is out of range.');
    }
    return paise;
  }

  /// Returns the unsigned whole rupee portion for display.
  static int wholeRupees(int paise) =>
      (paise ~/ AppConstants.paisePerRupee).abs();

  /// Returns the unsigned fraction for display, from 0 to 99.
  static int fractionalPaise(int paise) =>
      paise.remainder(AppConstants.paisePerRupee).abs();
}

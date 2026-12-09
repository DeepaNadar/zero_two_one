import '../constants/app_constants.dart';

abstract final class Validators {
  static final _digits = RegExp(r'^[0-9]+$');

  static String? positiveQuantity(String? value) {
    final input = value?.trim() ?? '';
    final quantity = int.tryParse(input, radix: 10);
    if (!_digits.hasMatch(input) || quantity == null || quantity <= 0) {
      return 'Enter a positive whole-number quantity.';
    }
    return null;
  }

  static String? mpin(String? value) {
    if (value == null ||
        value.length != AppConstants.mpinLength ||
        !_digits.hasMatch(value)) {
      return 'Enter a four-digit MPIN.';
    }
    return null;
  }
}

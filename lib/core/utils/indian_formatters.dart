import 'package:intl/intl.dart';

import '../constants/app_constants.dart';
import 'money.dart';

abstract final class IndianFormatters {
  static final _rupees = NumberFormat.decimalPattern(AppConstants.indianLocale);
  static final _percent = NumberFormat('0.00', AppConstants.indianLocale);

  static String currency(
    int paise, {
    bool showPositiveSign = false,
    bool showCurrencySymbol = true,
  }) {
    final sign = _sign(paise, showPositiveSign);
    final whole = _rupees.format(Money.wholeRupees(paise));
    final fraction = Money.fractionalPaise(paise).toString().padLeft(2, '0');
    final symbol = showCurrencySymbol ? AppConstants.rupeeSymbol : '';
    return '$sign$symbol$whole.$fraction';
  }

  /// Formats percentage points. A value of 1.25 represents 1.25%.
  static String percentage(num points, {bool showPositiveSign = false}) {
    if (!points.isFinite) return '—';

    final magnitude = _percent.format(points.abs());
    final sign = magnitude == '0.00' ? '' : _sign(points, showPositiveSign);
    return '$sign$magnitude%';
  }

  static String _sign(num value, bool showPositiveSign) {
    if (value < 0) return '-';
    if (value > 0 && showPositiveSign) return '+';
    return '';
  }
}

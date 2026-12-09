import 'package:flutter_test/flutter_test.dart';
import 'package:zero_two_one/core/errors/app_exception.dart';
import 'package:zero_two_one/core/utils/indian_formatters.dart';
import 'package:zero_two_one/core/utils/money.dart';
import 'package:zero_two_one/core/utils/validators.dart';

void main() {
  test('Rupee parsing keeps paise exact and rejects excess precision', () {
    expect(Money.parseRupeesToPaise('123456.78'), 12345678);
    expect(Money.parseRupeesToPaise(' -0.5 '), -50);
    expect(
      () => Money.parseRupeesToPaise('0.001'),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => Money.parseRupeesToPaise('92233720368547758.08'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('Currency uses Indian grouping and preserves paise and signs', () {
    expect(IndianFormatters.currency(1234567890), '₹1,23,45,678.90');
    expect(IndianFormatters.currency(-5), '-₹0.05');
    expect(IndianFormatters.currency(10, showPositiveSign: true), '+₹0.10');
    expect(
      IndianFormatters.currency(
        Money.parseRupeesToPaise('92233720368547758.07'),
      ),
      '₹92,23,37,20,36,85,47,758.07',
    );
  });

  test('Percentages accept percentage points and suppress signed zero', () {
    expect(IndianFormatters.percentage(1.25, showPositiveSign: true), '+1.25%');
    expect(IndianFormatters.percentage(-0.001), '0.00%');
    expect(IndianFormatters.percentage(double.nan), '—');
  });

  test('Quantity and MPIN validation require decimal digits', () {
    expect(Validators.positiveQuantity(' 12 '), isNull);
    expect(Validators.positiveQuantity('0'), isNotNull);
    expect(Validators.positiveQuantity('0x10'), isNotNull);
    expect(Validators.mpin('0123'), isNull);
    expect(Validators.mpin('1234\n'), isNotNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ai_expense_tracker/core/utils/arabic_digits.dart';
import 'package:smart_ai_expense_tracker/core/utils/money.dart';
import 'package:smart_ai_expense_tracker/core/utils/relative_date.dart';

void main() {
  group('Arabic digit normalization', () {
    test('converts both Arabic numeral sets without changing other text', () {
      expect(
        normalizeArabicDigits('أنفقت ٢٠ و ۳٥ ديناراً'),
        'أنفقت 20 و 35 ديناراً',
      );
    });
  });

  group('money helpers', () {
    test('stores LYD in integer millidirhams', () {
      expect(amountToMinorUnits(20.125, 'LYD'), 20125);
    });

    test('formats LYD with three fractional digits', () {
      expect(formatMinorUnits(20125, 'LYD', locale: 'en'), '20.125 LYD');
    });

    test('rejects invalid and non-positive amounts', () {
      expect(() => amountToMinorUnits(0, 'LYD'), throwsArgumentError);
      expect(() => amountToMinorUnits(double.infinity, 'LYD'), throwsArgumentError);
    });
  });

  group('relative dates', () {
    final now = DateTime(2026, 12, 17, 15);

    test('resolves English yesterday to the device calendar day', () {
      expect(resolveRelativeDate('spent 12 yesterday', now), DateTime(2026, 12, 16));
    });

    test('resolves Arabic أمس to the device calendar day', () {
      expect(resolveRelativeDate('أنفقت ١٢ أمس', now), DateTime(2026, 12, 16));
    });

    test('resolves last Friday to the previous Friday', () {
      expect(resolveRelativeDate('spent 20 LYD last Friday', now), DateTime(2026, 12, 11));
    });

    test('resolves Arabic weekday references', () {
      expect(resolveRelativeDate('أنفقت ٢٠ الجمعة الماضية', now), DateTime(2026, 12, 11));
    });
  });
}

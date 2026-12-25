import 'package:intl/intl.dart';

/// Converts a positive decimal major-unit amount to integer minor units.
int amountToMinorUnits(num amount, String currency) {
  if (!amount.isFinite || amount <= 0) {
    throw ArgumentError.value(amount, 'amount', 'Must be a positive amount.');
  }
  final fractionDigits = currencyFractionDigits(currency);
  final multiplier = _powerOfTen(fractionDigits);
  return (amount * multiplier).round();
}

/// Formats integer minor units without converting money through `double`.
String formatMinorUnits(
  int amountMinor,
  String currency, {
  String? locale,
}) {
  final digits = currencyFractionDigits(currency);
  final multiplier = _powerOfTen(digits);
  final whole = amountMinor.abs() ~/ multiplier;
  final remainder = amountMinor.abs() % multiplier;
  final number = NumberFormat.decimalPattern(locale)
      .format(whole)
      .replaceAll('\u00a0', ' ');
  final sign = amountMinor < 0 ? '-' : '';
  final decimal = digits == 0
      ? ''
      : '.${remainder.toString().padLeft(digits, '0')}';
  return '$sign$number$decimal $currency';
}

/// Returns an ungrouped decimal input string without floating-point conversion.
String minorUnitsToInput(int amountMinor, String currency) {
  final digits = currencyFractionDigits(currency);
  final multiplier = _powerOfTen(digits);
  final whole = amountMinor.abs() ~/ multiplier;
  final fraction = amountMinor.abs() % multiplier;
  final sign = amountMinor < 0 ? '-' : '';
  return digits == 0
      ? '$sign$whole'
      : '$sign$whole.${fraction.toString().padLeft(digits, '0')}';
}

int currencyFractionDigits(String currency) => currency.toUpperCase() == 'LYD'
    ? 3
    : NumberFormat.simpleCurrency(name: currency).decimalDigits ?? 2;

int _powerOfTen(int exponent) {
  var value = 1;
  for (var index = 0; index < exponent; index++) {
    value *= 10;
  }
  return value;
}

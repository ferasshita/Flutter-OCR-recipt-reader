/// Converts Arabic-Indic and Eastern Arabic-Indic numerals to Western digits.
String normalizeArabicDigits(String input) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
  final result = StringBuffer();

  for (final rune in input.runes) {
    final character = String.fromCharCode(rune);
    final arabicIndex = arabicIndic.indexOf(character);
    final easternIndex = easternArabicIndic.indexOf(character);
    if (arabicIndex >= 0) {
      result.write(arabicIndex);
    } else if (easternIndex >= 0) {
      result.write(easternIndex);
    } else {
      result.write(character);
    }
  }
  return result.toString();
}

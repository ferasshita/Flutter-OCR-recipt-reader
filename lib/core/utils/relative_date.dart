/// Resolves common English and Arabic relative-date terms against [now].
DateTime resolveRelativeDate(String text, DateTime now) {
  final normalized = normalizeForDate(text);
  if (normalized.contains('yesterday') || normalized.contains('امس')) {
    return DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
  }
  if (normalized.contains('today') || normalized.contains('اليوم')) {
    return DateTime(now.year, now.month, now.day);
  }

  const arabicWeekdays = <String, int>{
    'الاثنين': DateTime.monday,
    'الثلاثاء': DateTime.tuesday,
    'الاربعاء': DateTime.wednesday,
    'الأربعاء': DateTime.wednesday,
    'الخميس': DateTime.thursday,
    'الجمعة': DateTime.friday,
    'السبت': DateTime.saturday,
    'الأحد': DateTime.sunday,
    'الاحد': DateTime.sunday,
  };
  for (final entry in arabicWeekdays.entries) {
    if (normalized.contains(entry.key)) {
      return _previousWeekday(now, entry.value);
    }
  }

  final weekdayMatch = RegExp(
    r'\b(last\s+)?(monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b',
  ).firstMatch(normalized);
  if (weekdayMatch != null) {
    const weekdays = <String, int>{
      'monday': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'friday': DateTime.friday,
      'saturday': DateTime.saturday,
      'sunday': DateTime.sunday,
    };
    final weekday = weekdays[weekdayMatch.group(2)]!;
    return _previousWeekday(now, weekday);
  }
  return now;
}

DateTime _previousWeekday(DateTime now, int weekday) {
  var daysBack = (now.weekday - weekday) % 7;
  if (daysBack == 0) daysBack = 7;
  return DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: daysBack));
}

String normalizeForDate(String text) =>
    _normalizeArabicDigits(text)
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');

String _normalizeArabicDigits(String text) {
  return text.replaceAllMapped(
    RegExp(r'[\u0660-\u0669\u06F0-\u06F9]'),
        (match) {
      final code = match.group(0)!.codeUnitAt(0);
      return (code >= 0x06F0
          ? code - 0x06F0
          : code - 0x0660).toString();
    },
  );
}
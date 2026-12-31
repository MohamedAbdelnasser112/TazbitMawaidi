/// تنسيق التواريخ والأوقات بالعربي بشكل ثابت لا يعتمد على إعدادات المتصفح.
class AppDate {
  const AppDate._();

  static const List<String> months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> weekdays = <String>[
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static int _index(int value, int max) {
    if (value < 0) return 0;
    if (value > max) return max;
    return value;
  }

  static String month(DateTime date) => months[_index(date.month - 1, 11)];

  static String day(DateTime date) => date.day.toString();

  /// "31 ديسمبر 2026"
  static String long(DateTime date) => '${date.day} ${month(date)} ${date.year}';

  /// "الأربعاء 31 ديسمبر 2026"
  static String full(DateTime date) {
    final String weekday = weekdays[_index(date.weekday - 1, 6)];
    return '$weekday ${date.day} ${month(date)} ${date.year}';
  }

  /// "31 ديسمبر"
  static String medium(DateTime date) => '${date.day} ${month(date)}';

  /// "4:30 م"
  static String time(DateTime date) {
    final int hour24 = date.hour;
    int hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    final String minute = date.minute.toString().padLeft(2, '0');
    final String suffix = hour24 < 12 ? 'ص' : 'م';
    return '$hour12:$minute $suffix';
  }

  /// "4:30 م · 31 ديسمبر"
  static String dateTime(DateTime date) => '${time(date)} · ${medium(date)}';

  static DateTime _startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

  /// اليوم / غداً / أمس / التاريخ.
  static String relative(DateTime date) {
    final DateTime now = DateTime.now();
    final int diff = _startOfDay(date).difference(_startOfDay(now)).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    if (diff == -1) return 'أمس';
    if (date.year == now.year) return medium(date);
    return long(date);
  }

  /// "باقي 5 يوم" / "متأخر 2 يوم".
  static String distance(DateTime date) {
    final DateTime now = DateTime.now();
    final int diff = _startOfDay(date).difference(_startOfDay(now)).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'باقي يوم';
    if (diff == -1) return 'متأخر يوم';
    if (diff > 1) return 'باقي $diff يوم';
    return 'متأخر ${-diff} يوم';
  }

  /// تنسيق مختصر للبطاقات.
  static String badge(DateTime date) {
    final DateTime now = DateTime.now();
    final int diff = _startOfDay(date).difference(_startOfDay(now)).inDays;
    if (diff == 0) return time(date);
    if (diff == 1) return 'غداً ${time(date)}';
    if (diff == -1) return 'أمس ${time(date)}';
    return '${medium(date)} · ${time(date)}';
  }

  /// يجمع تاريخ يوم مع وقت من تاريخ آخر.
  static DateTime combine(DateTime daySource, DateTime timeSource) {
    return DateTime(
      daySource.year,
      daySource.month,
      daySource.day,
      timeSource.hour,
      timeSource.minute,
    );
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

/// خيارات وقت التنبيه قبل الموعد.
class ReminderOptions {
  const ReminderOptions._();

  static const List<int> minutes = <int>[0, 5, 10, 15, 30, 60, 120, 240, 1440];

  static String label(int value) {
    switch (value) {
      case 0:
        return 'في نفس وقت الموعد';
      case 5:
        return 'قبل 5 دقايق';
      case 10:
        return 'قبل 10 دقايق';
      case 15:
        return 'قبل ربع ساعة';
      case 30:
        return 'قبل نص ساعة';
      case 60:
        return 'قبل ساعة';
      case 120:
        return 'قبل ساعتين';
      case 240:
        return 'قبل 4 ساعات';
      case 1440:
        return 'قبل يوم';
      default:
        return 'قبل $value دقيقة';
    }
  }
}

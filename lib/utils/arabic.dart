// arabic.dart
// أدوات مساعدة: الأرقام العربية، أسماء الأيام، وتنسيق التواريخ

import 'package:intl/intl.dart';

const _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// يحوّل أي أرقام داخل النص إلى أرقام عربية (3 ← ٣)
String toArabicDigits(String text) {
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final digit = int.tryParse(char);
    buffer.write(digit == null ? char : _arabicDigits[digit]);
  }
  return buffer.toString();
}

/// رقم عربي (٣ بدل 3)
String arabicNumber(int n) => toArabicDigits(n.toString());

/// نسبة مئوية بالشكل المستخدم في iOS: ٪٦٠
String arabicPercent(double value) => '٪${arabicNumber((value * 100).round())}';

/// أسماء الأيام المختصرة (DateTime.weekday: الاثنين = 1 ... الأحد = 7)
const _dayNames = {
  DateTime.saturday: 'سبت',
  DateTime.sunday: 'أحد',
  DateTime.monday: 'اثنين',
  DateTime.tuesday: 'ثلاثاء',
  DateTime.wednesday: 'أربعاء',
  DateTime.thursday: 'خميس',
  DateTime.friday: 'جمعة',
};

String shortDayName(DateTime day) => _dayNames[day.weekday]!;

/// عناوين أعمدة التقويم (الأسبوع يبدأ من السبت)
const weekdayHeaders = ['سبت', 'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'];

/// تنسيقات التاريخ بالعربية
String formatFullDay(DateTime d) => toArabicDigits(DateFormat('EEEE d MMMM', 'ar').format(d));
String formatMonthYear(DateTime d) => toArabicDigits(DateFormat('MMMM y', 'ar').format(d));
String formatTime(DateTime d) => toArabicDigits(DateFormat('h:mm a', 'ar').format(d));
String formatShortDate(DateTime d) => toArabicDigits(DateFormat('d MMMM y', 'ar').format(d));

// ---- أدوات التاريخ ----

/// بداية اليوم (منتصف الليل)
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isToday(DateTime d) => isSameDay(d, DateTime.now());

/// أول يوم (السبت) في الأسبوع الذي يحتوي التاريخ
DateTime startOfWeek(DateTime d) {
  final day = dateOnly(d);
  final offset = (day.weekday - DateTime.saturday + 7) % 7;
  return DateTime(day.year, day.month, day.day - offset);
}

/// أيام الأسبوع الحالي من السبت إلى الجمعة
List<DateTime> currentWeekDays() {
  final start = startOfWeek(DateTime.now());
  return List.generate(7, (i) => DateTime(start.year, start.month, start.day + i));
}

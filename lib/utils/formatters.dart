import 'package:intl/intl.dart';

class Formatters {
  static final _currencyFmt = NumberFormat('#,##0.00', 'en_KE');
  static final _compactFmt = NumberFormat.compact(locale: 'en');

  static String currency(double amount) => 'KSh ${_currencyFmt.format(amount)}';
  static String compact(double amount) => _compactFmt.format(amount);
  static String compactAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return _currencyFmt.format(amount);
  }

  static String date(DateTime dt) => DateFormat('d MMM yyyy').format(dt);
  static String time(DateTime dt) => DateFormat('h:mm a').format(dt);
  static String dateShort(DateTime dt) => DateFormat('d MMM').format(dt);
  static String monthYear(DateTime dt) => DateFormat('MMMM yyyy').format(dt);
  static String dayOfWeek(DateTime dt) => DateFormat('EEE').format(dt);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime dt) => isSameDay(dt, DateTime.now());
  static bool isYesterday(DateTime dt) =>
      isSameDay(dt, DateTime.now().subtract(const Duration(days: 1)));

  static String relativeDate(DateTime dt) {
    if (isToday(dt)) return 'Today';
    if (isYesterday(dt)) return 'Yesterday';
    return date(dt);
  }
}

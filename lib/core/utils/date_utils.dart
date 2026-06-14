import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String getCurrentShift() {
    final hour = DateTime.now().hour;
    return (hour >= 6 && hour < 18) ? 'day' : 'night';
  }

  static String getShiftLabel(String shift) {
    return shift == 'day' ? 'Day Shift (6AM - 6PM)' : 'Night Shift (6PM - 6AM)';
  }

  static String getTodayString() {
    return formatDate(DateTime.now());
  }
}

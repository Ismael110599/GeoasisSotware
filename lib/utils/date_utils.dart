// lib/utils/date_utils.dart
import 'package:intl/intl.dart';

abstract class AppDateUtils {
  static String formatDate(DateTime date) {
    return DateFormat.yMMMMd('es').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat.yMd('es').format(date);
  }

  static String formatTime(DateTime time) {
    return DateFormat.Hm('es').format(time);
  }

  static String formatTimeRange(DateTime start, DateTime end) {
    return '${formatTime(start)} - ${formatTime(end)}';
  }

  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} a las ${formatTime(dateTime)}';
  }

  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Ahora mismo';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} minuto${difference.inMinutes == 1 ? '' : 's'}';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} hora${difference.inHours == 1 ? '' : 's'}';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} día${difference.inDays == 1 ? '' : 's'}';
    } else {
      return formatDateShort(date);
    }
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  static String getDayName(DateTime date) {
    return DateFormat.EEEE('es').format(date);
  }

  static String getMonthName(DateTime date) {
    return DateFormat.MMMM('es').format(date);
  }

  static DateTime? parseISOString(String? isoString) {
    if (isoString == null || isoString.isEmpty) return null;
    try {
      return DateTime.parse(isoString);
    } catch (e) {
      return null;
    }
  }

  static String toISOString(DateTime date) {
    return date.toIso8601String();
  }
}
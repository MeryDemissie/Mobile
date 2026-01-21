import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  static String formatMessageTime(DateTime date) {
    if (DateTime.now().difference(date).inDays < 1) {
      return DateFormat.jm().format(date); // 5:30 PM
    } else if (DateTime.now().difference(date).inDays < 7) {
      return DateFormat.E().format(date); // Mon
    } else {
      return DateFormat.yMd().format(date); // 1/21/2026
    }
  }

  static String formatLastSeen(DateTime date) {
    return timeago.format(date);
  }
}

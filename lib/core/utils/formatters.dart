import 'package:intl/intl.dart';

String longDate(DateTime date) =>
    DateFormat("EEEE d 'de' MMMM", 'es').format(date);

String shortDate(DateTime date) => DateFormat('dd MMM yyyy', 'es').format(date);

String shortTime(DateTime? date) =>
    date == null ? '—' : DateFormat('HH:mm').format(date);

String apiTime(String? time) {
  if (time == null || time.isEmpty) return '—';
  return time.length >= 5 ? time.substring(0, 5) : time;
}

String greetingFor(DateTime date) {
  if (date.hour < 12) return 'Buenos días';
  if (date.hour < 19) return 'Buenas tardes';
  return 'Buenas noches';
}

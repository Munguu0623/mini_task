import 'package:intl/intl.dart';

class DateFormatter {
  static final _displayFormat = DateFormat('yyyy.MM.dd');
  static final _apiFormat = DateFormat('yyyy-MM-dd');

  static String formatDisplay(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'Огноо тогтоогүй';
    try {
      final dt = DateTime.parse(isoDate);
      return _displayFormat.format(dt);
    } catch (_) {
      return 'Огноо тогтоогүй';
    }
  }

  static String formatForApi(DateTime dt) => _apiFormat.format(dt);

  static DateTime? tryParse(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
}

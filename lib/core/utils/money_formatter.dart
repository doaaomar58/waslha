import 'package:intl/intl.dart';

class MoneyFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0', 'en');

  static String format(int amount) {
    return '${_formatter.format(amount)} ل.س';
  }
}

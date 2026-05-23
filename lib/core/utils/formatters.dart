import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _compact = NumberFormat.compact(locale: 'en_IN');
  static final _pct = NumberFormat.percentPattern()..maximumFractionDigits = 1;

  static String inr(double amount) => _inr.format(amount);

  static String inrCompact(double amount) => '₹${_compact.format(amount)}';

  static String percent(double value) => _pct.format(value);

  static String monthlyInrLabel(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L/mo';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K/mo';
    return '₹${amount.toStringAsFixed(0)}/mo';
  }
}

import 'package:trading_app/core/money/money.dart';

class Formatters {
  Formatters._();

  /// Formats percentage like `+1.25%` or `-0.80%` or `0.00%`
  static String formatPercentage(double percent, {bool showSign = true}) {
    final signStr = showSign && percent > 0 ? '+' : '';
    return '$signStr${percent.toStringAsFixed(2)}%';
  }

  /// Formats change in money like `+₹12.50` or `-₹5.00`
  static String formatChangeMoney(Money change) {
    return change.formatRupees(showSymbol: true, showSign: true);
  }

  /// Formats datetime to HH:mm:ss string for live ticks
  static String formatTimestamp(DateTime dateTime) {
    final h = dateTime.hour.toString().padLeft(2, '0');
    final m = dateTime.minute.toString().padLeft(2, '0');
    final s = dateTime.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
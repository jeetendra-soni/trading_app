import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';

/// Handles Indian Market Session boundaries (Asia/Kolkata IST 09:15 - 15:30)
/// and timeframe candle start/end timestamps.
class MarketCalendarService {
  static const int marketStartHour = 9;
  static const int marketStartMinute = 15;
  static const int marketEndHour = 15;
  static const int marketEndMinute = 30;

  /// Check if timestamp falls on an Indian trading weekday (Mon-Fri)
  static bool isTradingDay(DateTime dateTime) {
    return dateTime.weekday >= DateTime.monday &&
        dateTime.weekday <= DateTime.friday;
  }

  /// Calculates the exact start boundary timestamp for a candle given a timeframe
  static DateTime getCandleStartTime(DateTime timestamp, ChartTimeframe timeframe) {
    switch (timeframe) {
      case ChartTimeframe.m1:
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          timestamp.hour,
          timestamp.minute,
        );
      case ChartTimeframe.m5:
        final minute = (timestamp.minute ~/ 5) * 5;
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          timestamp.hour,
          minute,
        );
      case ChartTimeframe.m15:
        final minute = (timestamp.minute ~/ 15) * 15;
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          timestamp.hour,
          minute,
        );
      case ChartTimeframe.m30:
        final minute = (timestamp.minute ~/ 30) * 30;
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          timestamp.hour,
          minute,
        );
      case ChartTimeframe.h1:
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          timestamp.hour,
        );
      case ChartTimeframe.h2:
        final hour = (timestamp.hour ~/ 2) * 2;
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          hour,
        );
      case ChartTimeframe.h4:
        final hour = (timestamp.hour ~/ 4) * 4;
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          hour,
        );
      case ChartTimeframe.d1:
        return DateTime(
          timestamp.year,
          timestamp.month,
          timestamp.day,
          marketStartHour,
          marketStartMinute,
        );
      case ChartTimeframe.w1:
        // Round back to Monday
        final monday =
            timestamp.subtract(Duration(days: timestamp.weekday - DateTime.monday));
        return DateTime(
          monday.year,
          monday.month,
          monday.day,
          marketStartHour,
          marketStartMinute,
        );
      case ChartTimeframe.mn1:
        return DateTime(
          timestamp.year,
          timestamp.month,
          1,
          marketStartHour,
          marketStartMinute,
        );
      case ChartTimeframe.y1:
      case ChartTimeframe.all:
        return DateTime(
          timestamp.year,
          1,
          1,
          marketStartHour,
          marketStartMinute,
        );
    }
  }

  /// Check if two timestamps belong to the same candle interval boundary
  static bool isSameCandleInterval(
    DateTime t1,
    DateTime t2,
    ChartTimeframe timeframe,
  ) {
    final start1 = getCandleStartTime(t1, timeframe);
    final start2 = getCandleStartTime(t2, timeframe);
    return start1.isAtSameMomentAs(start2);
  }
}
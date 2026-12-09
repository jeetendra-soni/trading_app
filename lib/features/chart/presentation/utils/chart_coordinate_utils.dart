import 'dart:math';

/// Utility functions for projecting price and time values to Canvas X/Y coordinates.
class ChartCoordinateUtils {
  /// Converts a price value in paise to Canvas Y position
  static double priceToY({
    required int priceInPaise,
    required int minPaise,
    required int maxPaise,
    required double chartHeight,
  }) {
    final range = max(1, maxPaise - minPaise);
    final ratio = (priceInPaise - minPaise) / range;
    return chartHeight * (1.0 - ratio.clamp(0.0, 1.0));
  }

  /// Converts Canvas Y position back to price value in paise
  static int yToPrice({
    required double y,
    required int minPaise,
    required int maxPaise,
    required double chartHeight,
  }) {
    if (chartHeight <= 0) return minPaise;
    final ratio = (1.0 - (y / chartHeight)).clamp(0.0, 1.0);
    final range = maxPaise - minPaise;
    return (minPaise + (range * ratio)).round();
  }
}
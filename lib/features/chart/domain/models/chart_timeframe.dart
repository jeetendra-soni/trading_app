/// Grouping categories for timeframes.
enum TimeframeCategory {
  intraday,
  hourly,
  daily,
  longTerm,
}

/// Represents supported financial chart timeframe intervals.
enum ChartTimeframe {
  m1('1m', '1 Minute', TimeframeCategory.intraday, Duration(minutes: 1)),
  m5('5m', '5 Minutes', TimeframeCategory.intraday, Duration(minutes: 5)),
  m15('15m', '15 Minutes', TimeframeCategory.intraday, Duration(minutes: 15)),
  m30('30m', '30 Minutes', TimeframeCategory.intraday, Duration(minutes: 30)),
  h1('1h', '1 Hour', TimeframeCategory.hourly, Duration(hours: 1)),
  h2('2h', '2 Hours', TimeframeCategory.hourly, Duration(hours: 2)),
  h4('4h', '4 Hours', TimeframeCategory.hourly, Duration(hours: 4)),
  d1('1D', '1 Day', TimeframeCategory.daily, Duration(days: 1)),
  w1('1W', '1 Week', TimeframeCategory.daily, Duration(days: 7)),
  mn1('1M', '1 Month', TimeframeCategory.daily, Duration(days: 30)),
  y1('1Y', '1 Year', TimeframeCategory.longTerm, Duration(days: 365)),
  all('ALL', 'All Time', TimeframeCategory.longTerm, Duration(days: 3650));

  final String label;
  final String description;
  final TimeframeCategory category;
  final Duration intervalDuration;

  const ChartTimeframe(
    this.label,
    this.description,
    this.category,
    this.intervalDuration,
  );

  bool get isIntraday =>
      category == TimeframeCategory.intraday || category == TimeframeCategory.hourly;

  static ChartTimeframe fromLabel(String label) {
    return ChartTimeframe.values.firstWhere(
      (tf) => tf.label.toLowerCase() == label.toLowerCase(),
      orElse: () => ChartTimeframe.d1,
    );
  }
}
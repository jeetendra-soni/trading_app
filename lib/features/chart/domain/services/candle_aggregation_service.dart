import 'dart:math';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/domain/services/market_calendar_service.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Service responsible for aggregating base 1-minute OHLCV candles
/// into higher-level timeframes (5m, 15m, 1h, 1D, 1W, 1M, 1Y).
class CandleAggregationService {
  /// Aggregates a list of fine-grained base candles into target timeframe candles
  static List<Candle> aggregateCandles(
    List<Candle> baseCandles,
    ChartTimeframe targetTimeframe,
  ) {
    if (baseCandles.isEmpty) return [];
    if (targetTimeframe == ChartTimeframe.m1) return List.from(baseCandles);

    final List<Candle> aggregated = [];
    List<Candle> currentGroup = [];
    DateTime? currentIntervalStart;

    for (final candle in baseCandles) {
      final intervalStart =
          MarketCalendarService.getCandleStartTime(candle.timestamp, targetTimeframe);

      if (currentIntervalStart == null ||
          !intervalStart.isAtSameMomentAs(currentIntervalStart)) {
        if (currentGroup.isNotEmpty) {
          aggregated.add(_mergeCandleGroup(currentGroup, currentIntervalStart!));
        }
        currentGroup = [candle];
        currentIntervalStart = intervalStart;
      } else {
        currentGroup.add(candle);
      }
    }

    if (currentGroup.isNotEmpty && currentIntervalStart != null) {
      aggregated.add(_mergeCandleGroup(currentGroup, currentIntervalStart));
    }

    return aggregated;
  }

  /// Merges a non-empty group of candles into a single aggregated candle
  static Candle _mergeCandleGroup(List<Candle> group, DateTime intervalStart) {
    final open = group.first.openInPaise;
    final close = group.last.closeInPaise;

    int high = group.first.highInPaise;
    int low = group.first.lowInPaise;
    int totalVolume = 0;

    for (final c in group) {
      if (c.highInPaise > high) high = c.highInPaise;
      if (c.lowInPaise < low) low = c.lowInPaise;
      totalVolume += c.volume;
    }

    return Candle(
      openInPaise: open,
      highInPaise: max(open, max(high, close)),
      lowInPaise: min(open, min(low, close)),
      closeInPaise: close,
      volume: totalVolume,
      timestamp: intervalStart,
    );
  }

  /// Incrementally updates the latest active candle with a new market tick
  static Candle updateActiveCandleWithTick(
    Candle currentActiveCandle,
    int newPriceInPaise,
    int tickVolume,
  ) {
    return Candle(
      openInPaise: currentActiveCandle.openInPaise,
      highInPaise: max(currentActiveCandle.highInPaise, newPriceInPaise),
      lowInPaise: min(currentActiveCandle.lowInPaise, newPriceInPaise),
      closeInPaise: newPriceInPaise,
      volume: currentActiveCandle.volume + tickVolume,
      timestamp: currentActiveCandle.timestamp,
    );
  }
}
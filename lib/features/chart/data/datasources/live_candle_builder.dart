import 'dart:async';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/domain/services/candle_aggregation_service.dart';
import 'package:trading_app/features/chart/domain/services/market_calendar_service.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Listens to live price ticks from MockMarketFeed and emits updated live candles for a target timeframe.
class LiveCandleBuilder {
  final MockMarketFeed _marketFeed;

  LiveCandleBuilder(this._marketFeed);

  /// Returns a stream emitting updated live active candles for a stock and timeframe
  Stream<Candle> watchLiveCandle(
    String symbol,
    ChartTimeframe timeframe,
    Candle initialActiveCandle,
  ) {
    Candle activeCandle = initialActiveCandle;

    return _marketFeed.marketStream.map((priceMap) {
      final ticker = priceMap[symbol];
      if (ticker == null) return activeCandle;

      final now = ticker.timestamp;
      final isNewInterval = !MarketCalendarService.isSameCandleInterval(
        activeCandle.timestamp,
        now,
        timeframe,
      );

      if (isNewInterval) {
        // Roll over to a new candle
        final newIntervalStart =
            MarketCalendarService.getCandleStartTime(now, timeframe);
        activeCandle = Candle(
          openInPaise: ticker.ltpInPaise,
          highInPaise: ticker.ltpInPaise,
          lowInPaise: ticker.ltpInPaise,
          closeInPaise: ticker.ltpInPaise,
          volume: 50,
          timestamp: newIntervalStart,
        );
      } else {
        // Update current candle
        activeCandle = CandleAggregationService.updateActiveCandleWithTick(
          activeCandle,
          ticker.ltpInPaise,
          15,
        );
      }

      return activeCandle;
    });
  }
}
import 'package:trading_app/features/chart/data/datasources/historical_candle_generator.dart';
import 'package:trading_app/features/chart/data/datasources/live_candle_builder.dart';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/domain/repositories/chart_repository.dart';
import 'package:trading_app/features/chart/domain/services/candle_aggregation_service.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

class MockChartRepository implements ChartRepository {
  final LiveCandleBuilder _liveCandleBuilder;
  final Map<String, List<Candle>> _base1mCache = {};

  MockChartRepository(MockMarketFeed marketFeed)
      : _liveCandleBuilder = LiveCandleBuilder(marketFeed);

  @override
  Future<List<Candle>> getHistoricalCandles(
    String symbol,
    ChartTimeframe timeframe,
  ) async {
    if (!_base1mCache.containsKey(symbol)) {
      _base1mCache[symbol] =
          HistoricalCandleGenerator.generateBase1mCandles(symbol);
    }

    final baseCandles = _base1mCache[symbol]!;
    return CandleAggregationService.aggregateCandles(baseCandles, timeframe);
  }

  @override
  Stream<Candle> watchLiveCandles(
    String symbol,
    ChartTimeframe timeframe,
  ) async* {
    final historical = await getHistoricalCandles(symbol, timeframe);
    final initialActive = historical.isNotEmpty
        ? historical.last
        : Candle(
            openInPaise: 100000,
            highInPaise: 100000,
            lowInPaise: 100000,
            closeInPaise: 100000,
            volume: 0,
            timestamp: DateTime.now(),
          );

    yield* _liveCandleBuilder.watchLiveCandle(symbol, timeframe, initialActive);
  }
}
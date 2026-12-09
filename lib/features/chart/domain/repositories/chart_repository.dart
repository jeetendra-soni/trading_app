import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

abstract class ChartRepository {
  Future<List<Candle>> getHistoricalCandles(
    String symbol,
    ChartTimeframe timeframe,
  );

  Stream<Candle> watchLiveCandles(
    String symbol,
    ChartTimeframe timeframe,
  );
}
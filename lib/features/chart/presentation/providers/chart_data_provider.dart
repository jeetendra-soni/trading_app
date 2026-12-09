import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/chart/data/repositories/mock_chart_repository.dart';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';
import 'package:trading_app/features/chart/domain/repositories/chart_repository.dart';
import 'package:trading_app/features/chart/domain/services/indicator_calculation_service.dart';
import 'package:trading_app/features/chart/presentation/providers/chart_indicator_provider.dart';
import 'package:trading_app/features/chart/presentation/providers/selected_timeframe_provider.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';

final chartRepositoryProvider = Provider<ChartRepository>((ref) {
  final feed = ref.watch(mockMarketFeedProvider);
  return MockChartRepository(feed);
});

final selectedStockSymbolProvider = StateProvider<String>((ref) => 'RELIANCE');

class ChartState {
  final String symbol;
  final ChartTimeframe timeframe;
  final List<Candle> candles;
  final Map<String, List<IndicatorValue>> indicatorValues;
  final bool isLoading;

  const ChartState({
    required this.symbol,
    required this.timeframe,
    required this.candles,
    required this.indicatorValues,
    this.isLoading = false,
  });

  Candle? get latestCandle => candles.isNotEmpty ? candles.last : null;
}

final chartDataProvider =
    StreamProvider.autoDispose<ChartState>((ref) async* {
  final symbol = ref.watch(selectedStockSymbolProvider);
  final timeframe = ref.watch(selectedTimeframeProvider);
  final repo = ref.watch(chartRepositoryProvider);
  final activeIndicators = ref.watch(chartIndicatorProvider);

  // Load historical candles
  final historical = await repo.getHistoricalCandles(symbol, timeframe);

  Map<String, List<IndicatorValue>> calculateIndicators(List<Candle> series) {
    final Map<String, List<IndicatorValue>> values = {};
    for (final config in activeIndicators) {
      if (config.isEnabled) {
        values[config.id] =
            IndicatorCalculationService.calculate(series, config);
      }
    }
    return values;
  }

  // Yield initial historical state
  yield ChartState(
    symbol: symbol,
    timeframe: timeframe,
    candles: historical,
    indicatorValues: calculateIndicators(historical),
  );

  // Listen to live candle stream
  await for (final liveActiveCandle in repo.watchLiveCandles(symbol, timeframe)) {
    if (historical.isEmpty) continue;

    final updatedCandles = List<Candle>.from(historical);
    if (updatedCandles.last.timestamp
        .isAtSameMomentAs(liveActiveCandle.timestamp)) {
      updatedCandles[updatedCandles.length - 1] = liveActiveCandle;
    } else {
      updatedCandles.add(liveActiveCandle);
    }

    yield ChartState(
      symbol: symbol,
      timeframe: timeframe,
      candles: updatedCandles,
      indicatorValues: calculateIndicators(updatedCandles),
    );
  }
});
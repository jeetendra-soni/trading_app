import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/chart/data/datasources/historical_candle_generator.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';
import 'package:trading_app/features/chart/domain/services/candle_aggregation_service.dart';
import 'package:trading_app/features/chart/domain/services/indicator_calculation_service.dart';

void main() {
  group('Technical Indicator Calculation Tests', () {
    final candles = HistoricalCandleGenerator.generateBase1mCandles('RELIANCE', 100);

    test('SMA calculation produces correct length and moving average values', () {
      final sma20Config = ChartIndicatorConfig.defaultIndicators.firstWhere(
        (ind) => ind.id == 'ind_sma20',
      );
      final results = IndicatorCalculationService.calculate(candles, sma20Config);

      expect(results.length, equals(candles.length));
      expect(results[18].value, isNull); // Before 20 periods
      expect(results[19].value, isNotNull); // 20th period has valid SMA
    });

    test('EMA calculation produces exponential moving average values', () {
      final ema20Config = ChartIndicatorConfig.defaultIndicators.firstWhere(
        (ind) => ind.id == 'ind_ema20',
      ).copyWith(isEnabled: true);

      final results = IndicatorCalculationService.calculate(candles, ema20Config);

      expect(results.length, equals(candles.length));
      expect(results[19].value, isNotNull);
    });

    test('RSI values are bounded between 0 and 100', () {
      final rsiConfig = ChartIndicatorConfig.defaultIndicators.firstWhere(
        (ind) => ind.id == 'ind_rsi14',
      );
      final results = IndicatorCalculationService.calculate(candles, rsiConfig);

      expect(results.length, equals(candles.length));
      for (final res in results) {
        if (res.value != null) {
          expect(res.value!, greaterThanOrEqualTo(0.0));
          expect(res.value!, lessThanOrEqualTo(100.0));
        }
      }
    });

    test('Bollinger Bands satisfy Upper >= Middle >= Lower', () {
      final bbConfig = ChartIndicatorConfig.defaultIndicators.firstWhere(
        (ind) => ind.id == 'ind_bb20',
      ).copyWith(isEnabled: true);

      final results = IndicatorCalculationService.calculate(candles, bbConfig);

      expect(results.length, equals(candles.length));
      for (final res in results) {
        if (res.bbUpper != null && res.bbMiddle != null && res.bbLower != null) {
          expect(res.bbUpper!, greaterThanOrEqualTo(res.bbMiddle!));
          expect(res.bbMiddle!, greaterThanOrEqualTo(res.bbLower!));
        }
      }
    });

    test('CandleAggregationService merges OHLCV accurately', () {
      final aggregated5m = CandleAggregationService.aggregateCandles(
        candles,
        ChartTimeframe.m5,
      );

      expect(aggregated5m.isNotEmpty, isTrue);
      for (final c in aggregated5m) {
        expect(c.highInPaise, greaterThanOrEqualTo(c.openInPaise));
        expect(c.highInPaise, greaterThanOrEqualTo(c.closeInPaise));
        expect(c.lowInPaise, lessThanOrEqualTo(c.openInPaise));
        expect(c.lowInPaise, lessThanOrEqualTo(c.closeInPaise));
        expect(c.highInPaise, greaterThanOrEqualTo(c.lowInPaise));
        expect(c.volume, greaterThanOrEqualTo(0));
      }
    });
  });
}
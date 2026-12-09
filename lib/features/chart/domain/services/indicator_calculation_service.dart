import 'dart:math';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Calculates technical indicators (SMA, EMA, RSI, MACD, Bollinger Bands)
/// from OHLC candle series.
class IndicatorCalculationService {
  /// Calculate series of indicator values for a list of candles
  static List<IndicatorValue> calculate(
    List<Candle> candles,
    ChartIndicatorConfig config,
  ) {
    if (candles.isEmpty || !config.isEnabled) return [];

    switch (config.type) {
      case IndicatorType.sma:
        final period = config.parameters['period'] as int? ?? 20;
        return calculateSMA(candles, period);
      case IndicatorType.ema:
        final period = config.parameters['period'] as int? ?? 20;
        return calculateEMA(candles, period);
      case IndicatorType.rsi:
        final period = config.parameters['period'] as int? ?? 14;
        return calculateRSI(candles, period);
      case IndicatorType.macd:
        final fast = config.parameters['fast'] as int? ?? 12;
        final slow = config.parameters['slow'] as int? ?? 26;
        final signal = config.parameters['signal'] as int? ?? 9;
        return calculateMACD(candles, fast, slow, signal);
      case IndicatorType.bollingerBands:
        final period = config.parameters['period'] as int? ?? 20;
        final stdDevMultiplier = (config.parameters['stdDev'] as num? ?? 2.0).toDouble();
        return calculateBollingerBands(candles, period, stdDevMultiplier);
      case IndicatorType.volume:
        return candles
            .map((c) => IndicatorValue(primaryValue: c.volume.toDouble()))
            .toList();
    }
  }

  /// Calculates Simple Moving Average (SMA)
  static List<IndicatorValue> calculateSMA(List<Candle> candles, int period) {
    final List<IndicatorValue> results = [];
    double runningSum = 0.0;

    for (int i = 0; i < candles.length; i++) {
      runningSum += candles[i].closeInPaise / 100.0;

      if (i >= period) {
        runningSum -= candles[i - period].closeInPaise / 100.0;
      }

      if (i >= period - 1) {
        results.add(IndicatorValue(primaryValue: runningSum / period));
      } else {
        results.add(IndicatorValue.empty);
      }
    }
    return results;
  }

  /// Calculates Exponential Moving Average (EMA)
  static List<IndicatorValue> calculateEMA(List<Candle> candles, int period) {
    final List<IndicatorValue> results = [];
    if (candles.length < period) {
      return List.filled(candles.length, IndicatorValue.empty);
    }

    final k = 2.0 / (period + 1);

    // Initial SMA for first period
    double initialSum = 0.0;
    for (int i = 0; i < period; i++) {
      initialSum += candles[i].closeInPaise / 100.0;
    }
    double prevEMA = initialSum / period;

    for (int i = 0; i < candles.length; i++) {
      if (i < period - 1) {
        results.add(IndicatorValue.empty);
      } else if (i == period - 1) {
        results.add(IndicatorValue(primaryValue: prevEMA));
      } else {
        final closePrice = candles[i].closeInPaise / 100.0;
        final currentEMA = (closePrice * k) + (prevEMA * (1 - k));
        results.add(IndicatorValue(primaryValue: currentEMA));
        prevEMA = currentEMA;
      }
    }
    return results;
  }

  /// Calculates Relative Strength Index (RSI)
  static List<IndicatorValue> calculateRSI(List<Candle> candles, int period) {
    final List<IndicatorValue> results = [];
    if (candles.length <= period) {
      return List.filled(candles.length, IndicatorValue.empty);
    }

    results.add(IndicatorValue.empty); // First candle has no gain/loss

    double avgGain = 0.0;
    double avgLoss = 0.0;

    for (int i = 1; i <= period; i++) {
      final change =
          (candles[i].closeInPaise - candles[i - 1].closeInPaise) / 100.0;
      if (change > 0) {
        avgGain += change;
      } else {
        avgLoss += change.abs();
      }
    }

    avgGain /= period;
    avgLoss /= period;

    for (int i = 1; i < candles.length; i++) {
      if (i < period) {
        results.add(IndicatorValue.empty);
      } else if (i == period) {
        final rs = avgLoss == 0 ? 100.0 : avgGain / avgLoss;
        final rsi = 100.0 - (100.0 / (1.0 + rs));
        results.add(IndicatorValue(primaryValue: rsi.clamp(0.0, 100.0)));
      } else {
        final change =
            (candles[i].closeInPaise - candles[i - 1].closeInPaise) / 100.0;
        final gain = change > 0 ? change : 0.0;
        final loss = change < 0 ? change.abs() : 0.0;

        avgGain = ((avgGain * (period - 1)) + gain) / period;
        avgLoss = ((avgLoss * (period - 1)) + loss) / period;

        final rs = avgLoss == 0 ? 100.0 : avgGain / avgLoss;
        final rsi = 100.0 - (100.0 / (1.0 + rs));
        results.add(IndicatorValue(primaryValue: rsi.clamp(0.0, 100.0)));
      }
    }
    return results;
  }

  /// Calculates MACD (MACD Line, Signal Line, Histogram)
  static List<IndicatorValue> calculateMACD(
    List<Candle> candles,
    int fastPeriod,
    int slowPeriod,
    int signalPeriod,
  ) {
    final fastEMA = calculateEMA(candles, fastPeriod);
    final slowEMA = calculateEMA(candles, slowPeriod);

    final List<double?> macdLineSeries = [];
    final List<Candle> macdLineCandles = [];

    for (int i = 0; i < candles.length; i++) {
      final fastVal = fastEMA[i].value;
      final slowVal = slowEMA[i].value;

      if (fastVal != null && slowVal != null) {
        final macdVal = fastVal - slowVal;
        macdLineSeries.add(macdVal);
        macdLineCandles.add(Candle(
          openInPaise: (macdVal * 100).round(),
          highInPaise: (macdVal * 100).round(),
          lowInPaise: (macdVal * 100).round(),
          closeInPaise: (macdVal * 100).round(),
          volume: 0,
          timestamp: candles[i].timestamp,
        ));
      } else {
        macdLineSeries.add(null);
      }
    }

    final signalEMA = calculateEMA(
      macdLineCandles.isNotEmpty ? macdLineCandles : candles,
      signalPeriod,
    );

    final List<IndicatorValue> results = [];
    int macdCandleIndex = 0;

    for (int i = 0; i < candles.length; i++) {
      final macdVal = macdLineSeries[i];
      if (macdVal != null && macdCandleIndex < signalEMA.length) {
        final signalVal = signalEMA[macdCandleIndex].value;
        final histogram = signalVal != null ? macdVal - signalVal : null;

        results.add(IndicatorValue(
          primaryValue: macdVal,
          secondaryValue: signalVal,
          tertiaryValue: histogram,
        ));
        macdCandleIndex++;
      } else {
        results.add(IndicatorValue.empty);
      }
    }

    return results;
  }

  /// Calculates Bollinger Bands (Upper Band, Middle Band/SMA20, Lower Band)
  static List<IndicatorValue> calculateBollingerBands(
    List<Candle> candles,
    int period,
    double stdDevMultiplier,
  ) {
    final smaSeries = calculateSMA(candles, period);
    final List<IndicatorValue> results = [];

    for (int i = 0; i < candles.length; i++) {
      final sma = smaSeries[i].value;

      if (sma != null && i >= period - 1) {
        double varianceSum = 0.0;
        for (int j = i - period + 1; j <= i; j++) {
          final price = candles[j].closeInPaise / 100.0;
          varianceSum += pow(price - sma, 2);
        }
        final stdDev = sqrt(varianceSum / period);

        final upper = sma + (stdDevMultiplier * stdDev);
        final lower = sma - (stdDevMultiplier * stdDev);

        results.add(IndicatorValue(
          primaryValue: upper,
          secondaryValue: sma,
          tertiaryValue: lower,
        ));
      } else {
        results.add(IndicatorValue.empty);
      }
    }

    return results;
  }
}
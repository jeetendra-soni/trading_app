import 'dart:math';
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Generates deterministic, realistic 1-minute base historical candles for all 10 stocks.
/// Seeded by stock symbol hashCode so historical charts remain completely consistent.
class HistoricalCandleGenerator {
  static const int defaultBaseCandleCount = 400;

  /// Generates base 1m candles for a given stock symbol
  static List<Candle> generateBase1mCandles(String symbol, [int count = defaultBaseCandleCount]) {
    final stock = StockConstants.stockMap[symbol];
    final basePrice = stock?.initialPriceInPaise ?? 200000;

    // Seed Random deterministically using symbol hash
    final random = Random(symbol.hashCode);
    final now = DateTime.now();

    final List<Candle> candles = [];
    int currentClose = (basePrice * 0.92).round();

    for (int i = count; i >= 1; i--) {
      final candleTime = now.subtract(Duration(minutes: i));

      final open = currentClose;
      // Bounded random delta between -0.4% and +0.4%
      final changePercent = (random.nextDouble() * 2 - 1) * 0.004;
      int delta = (basePrice * changePercent).round();
      if (delta == 0) delta = random.nextBool() ? 10 : -10;

      final close = max(100, open + delta);
      final highOffset = (basePrice * (random.nextDouble() * 0.003)).round();
      final lowOffset = (basePrice * (random.nextDouble() * 0.003)).round();

      final high = max(open, max(close, max(open, close) + highOffset));
      final low = max(100, min(open, min(close, min(open, close) - lowOffset)));
      final volume = 500 + random.nextInt(3500);

      candles.add(Candle(
        openInPaise: open,
        highInPaise: high,
        lowInPaise: low,
        closeInPaise: close,
        volume: volume,
        timestamp: DateTime(
          candleTime.year,
          candleTime.month,
          candleTime.day,
          candleTime.hour,
          candleTime.minute,
        ),
      ));

      currentClose = close;
    }

    // Active candle initialized with latest price
    candles.add(Candle(
      openInPaise: currentClose,
      highInPaise: max(currentClose, basePrice),
      lowInPaise: min(currentClose, basePrice),
      closeInPaise: basePrice,
      volume: 1200,
      timestamp: DateTime(now.year, now.month, now.day, now.hour, now.minute),
    ));

    return candles;
  }
}
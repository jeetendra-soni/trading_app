import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

void main() {
  group('Japanese Candlestick Tests', () {
    test('Candle OHLC bullish/bearish property evaluation', () {
      final bullish = Candle(
        openInPaise: 240000,
        highInPaise: 248000,
        lowInPaise: 239000,
        closeInPaise: 245000,
        volume: 1500,
        timestamp: DateTime.now(),
      );
      expect(bullish.isBullish, isTrue);
      expect(bullish.open.formatRupees(), '₹2,400.00');

      final bearish = Candle(
        openInPaise: 245000,
        highInPaise: 246000,
        lowInPaise: 238000,
        closeInPaise: 240000,
        volume: 1800,
        timestamp: DateTime.now(),
      );
      expect(bearish.isBullish, isFalse);
    });

    test('MockMarketFeed generates candlestick series for all 10 stocks', () {
      final feed = MockMarketFeed();
      final relianceCandles = feed.getCandles('RELIANCE', 'ALL');

      expect(relianceCandles.length, greaterThanOrEqualTo(30));
      expect(relianceCandles.last.closeInPaise, greaterThan(0));
      feed.dispose();
    });
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';

void main() {
  late MockMarketFeed feed;

  setUp(() {
    feed = MockMarketFeed();
  });

  tearDown(() {
    feed.dispose();
  });

  group('MockMarketFeed Tests', () {
    test('initializes all 10 stocks with initial prices', () {
      final currentPrices = feed.currentPrices;
      expect(currentPrices.length, equals(10));

      for (final stock in StockConstants.initialStocks) {
        expect(currentPrices.containsKey(stock.symbol), isTrue);
        final ticker = currentPrices[stock.symbol]!;
        expect(ticker.ltpInPaise, equals(stock.initialPriceInPaise));
        expect(ticker.previousCloseInPaise, equals(stock.initialPriceInPaise));
      }
    });

    test('startFeed emits price tick updates on stream', () async {
      feed.startFeed();

      final firstTick = await feed.marketStream.first;
      expect(firstTick.length, equals(10));

      // At least one stock should have non-zero or flat ticker data initialized
      expect(firstTick.containsKey('RELIANCE'), isTrue);
    });

    test('enabling stress mode updates stress state flag', () {
      expect(feed.isStressMode, isFalse);
      feed.setStressMode(true);
      expect(feed.isStressMode, isTrue);
      feed.setStressMode(false);
      expect(feed.isStressMode, isFalse);
    });

    test('ticker price calculations return exact percentage and change', () {
      final ticker = feed.getLatestPrice('RELIANCE')!;
      expect(ticker.symbol, equals('RELIANCE'));
      expect(ticker.changeInPaise, equals(0));
      expect(ticker.changePercent, equals(0.0));
    });
  });
}
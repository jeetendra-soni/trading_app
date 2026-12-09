import 'dart:async';
import 'dart:math';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';

/// Centralized Mock Market Data Service generating real-time live price ticks
/// and multi-timeframe Japanese Candlestick OHLC series.
class MockMarketFeed {
  final Map<String, TickerData> _latestPrices = {};
  final Map<String, int> _previousClosePrices = {};
  final Map<String, List<Candle>> _stockCandles = {};
  final StreamController<Map<String, TickerData>> _marketStreamController =
      StreamController<Map<String, TickerData>>.broadcast();

  Timer? _tickTimer;
  bool _isStressMode = false;
  Duration _currentInterval =
      const Duration(milliseconds: AppConstants.defaultTickIntervalMs);
  final Random _random = Random();

  MockMarketFeed() {
    _initializeFeed();
    _generateHistoricalCandles();
  }

  Stream<Map<String, TickerData>> get marketStream =>
      _marketStreamController.stream;

  Map<String, TickerData> get currentPrices => Map.unmodifiable(_latestPrices);

  bool get isStressMode => _isStressMode;

  void _initializeFeed() {
    final now = DateTime.now();
    for (final stock in StockConstants.initialStocks) {
      final initialPaise = stock.initialPriceInPaise;
      _previousClosePrices[stock.symbol] = initialPaise;
      _latestPrices[stock.symbol] = TickerData(
        symbol: stock.symbol,
        ltpInPaise: initialPaise,
        previousCloseInPaise: initialPaise,
        timestamp: now,
        tickDirection: TickDirection.flat,
      );
    }
  }

  void _generateHistoricalCandles() {
    final now = DateTime.now();
    for (final stock in StockConstants.initialStocks) {
      final symbol = stock.symbol;
      final basePrice = stock.initialPriceInPaise;
      final List<Candle> candles = [];

      int currentClose = (basePrice * 0.90).round();

      // Generate 60 historical candles
      for (int i = 60; i >= 1; i--) {
        final candleTime = now.subtract(Duration(minutes: i * 5));
        final open = currentClose;
        final delta = (basePrice * ((_random.nextDouble() * 2 - 1) * 0.012)).round();
        final close = max(100, open + delta);
        final high = max(open, close) + (basePrice * (_random.nextDouble() * 0.008)).round();
        final low = max(100, min(open, close) - (basePrice * (_random.nextDouble() * 0.008)).round());
        final volume = 800 + _random.nextInt(3500);

        candles.add(Candle(
          openInPaise: open,
          highInPaise: high,
          lowInPaise: low,
          closeInPaise: close,
          volume: volume,
          timestamp: candleTime,
        ));

        currentClose = close;
      }

      // Active candle
      candles.add(Candle(
        openInPaise: currentClose,
        highInPaise: max(currentClose, basePrice),
        lowInPaise: min(currentClose, basePrice),
        closeInPaise: basePrice,
        volume: 1500,
        timestamp: now,
      ));

      _stockCandles[symbol] = candles;
    }
  }

  void startFeed() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(_currentInterval, (_) => _generateTick());
  }

  void stopFeed() {
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  void setStressMode(bool enable) {
    _isStressMode = enable;
    _currentInterval = Duration(
      milliseconds: enable
          ? AppConstants.stressTickIntervalMs
          : AppConstants.defaultTickIntervalMs,
    );
    if (_tickTimer != null) {
      startFeed();
    }
  }

  void _generateTick() {
    if (_latestPrices.isEmpty) return;

    final now = DateTime.now();
    final symbols = StockConstants.stockMap.keys.toList();

    final countToUpdate = _isStressMode
        ? 3 + _random.nextInt(3)
        : 1 + _random.nextInt(2);

    for (int i = 0; i < countToUpdate; i++) {
      final randomSymbol = symbols[_random.nextInt(symbols.length)];
      final currentData = _latestPrices[randomSymbol];
      if (currentData == null) continue;

      final currentPaise = currentData.ltpInPaise;

      final changePercent =
          (_random.nextDouble() * 2 - 1) * AppConstants.maxPriceTickChangePercent;
      int deltaPaise = (currentPaise * (changePercent / 100.0)).round();

      if (deltaPaise == 0) {
        deltaPaise = _random.nextBool() ? 10 : -10;
      }

      final newPaise = max(100, currentPaise + deltaPaise);
      final tickDirection = newPaise > currentPaise
          ? TickDirection.up
          : (newPaise < currentPaise ? TickDirection.down : TickDirection.flat);

      final updatedData = TickerData(
        symbol: randomSymbol,
        ltpInPaise: newPaise,
        previousCloseInPaise:
            _previousClosePrices[randomSymbol] ?? currentData.previousCloseInPaise,
        timestamp: now,
        tickDirection: tickDirection,
      );

      _latestPrices[randomSymbol] = updatedData;

      final candles = _stockCandles[randomSymbol];
      if (candles != null && candles.isNotEmpty) {
        final lastCandle = candles.last;
        final updatedCandle = Candle(
          openInPaise: lastCandle.openInPaise,
          highInPaise: max(lastCandle.highInPaise, newPaise),
          lowInPaise: min(lastCandle.lowInPaise, newPaise),
          closeInPaise: newPaise,
          volume: lastCandle.volume + 15,
          timestamp: now,
        );
        candles[candles.length - 1] = updatedCandle;
      }
    }

    _marketStreamController.add(Map.unmodifiable(_latestPrices));
  }

  TickerData? getLatestPrice(String symbol) => _latestPrices[symbol];

  /// Get candles filtered & sampled by timeframe ('1D', '1W', '1M', '1Y', 'ALL')
  List<Candle> getCandles(String symbol, [String timeframe = '1D']) {
    final allCandles = _stockCandles[symbol] ?? [];
    if (allCandles.isEmpty) return [];

    switch (timeframe) {
      case '1D':
        return allCandles.take(20).toList();
      case '1W':
        return allCandles.take(35).toList();
      case '1M':
        return allCandles.take(45).toList();
      case '1Y':
      case 'ALL':
      default:
        return allCandles;
    }
  }

  void dispose() {
    stopFeed();
    _marketStreamController.close();
  }
}
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/domain/models/stock.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';
import 'package:trading_app/features/market/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MockMarketFeed _marketFeed;

  MarketRepositoryImpl(this._marketFeed) {
    _marketFeed.startFeed();
  }

  @override
  List<Stock> getAllStocks() => StockConstants.initialStocks;

  @override
  Stock? getStockBySymbol(String symbol) => StockConstants.stockMap[symbol];

  @override
  Stream<Map<String, TickerData>> getMarketStream() => _marketFeed.marketStream;

  @override
  Map<String, TickerData> getCurrentPrices() => _marketFeed.currentPrices;

  @override
  TickerData? getLatestPrice(String symbol) => _marketFeed.getLatestPrice(symbol);

  @override
  List<Candle> getCandles(String symbol, [String timeframe = '1D']) =>
      _marketFeed.getCandles(symbol, timeframe);

  @override
  void setStressMode(bool enable) => _marketFeed.setStressMode(enable);

  @override
  bool isStressMode() => _marketFeed.isStressMode;
}
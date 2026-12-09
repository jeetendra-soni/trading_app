import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/domain/models/stock.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';

abstract class MarketRepository {
  List<Stock> getAllStocks();
  Stock? getStockBySymbol(String symbol);
  Stream<Map<String, TickerData>> getMarketStream();
  Map<String, TickerData> getCurrentPrices();
  TickerData? getLatestPrice(String symbol);
  List<Candle> getCandles(String symbol, [String timeframe = '1D']);
  void setStressMode(bool enable);
  bool isStressMode();
}
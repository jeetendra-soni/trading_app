import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants/stock_constants.dart';
import 'package:trading_app/features/market/domain/models/stock.dart';

/// App-wide static stock definitions provider
final allStocksProvider = Provider<List<Stock>>((ref) {
  return StockConstants.initialStocks;
});
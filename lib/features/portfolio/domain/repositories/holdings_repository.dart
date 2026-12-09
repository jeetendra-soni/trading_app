import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';

abstract class HoldingsRepository {
  Future<List<HoldingModel>> getHoldings();
  Future<HoldingModel?> getHoldingBySymbol(String symbol);
  Future<void> saveHolding(HoldingModel holding);
  Future<void> deleteHolding(String symbol);
}
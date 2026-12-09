import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/portfolio/domain/repositories/holdings_repository.dart';

class HoldingsRepositoryImpl implements HoldingsRepository {
  final Box _box;

  HoldingsRepositoryImpl([Box? box])
      : _box = box ?? Hive.box(AppConstants.holdingsBoxName);

  @override
  Future<List<HoldingModel>> getHoldings() async {
    final rawData = _box.values.toList();
    return rawData.map((e) {
      final Map<String, dynamic> jsonMap =
          e is String ? jsonDecode(e) : Map<String, dynamic>.from(e as Map);
      return HoldingModel.fromJson(jsonMap);
    }).toList();
  }

  @override
  Future<HoldingModel?> getHoldingBySymbol(String symbol) async {
    final raw = _box.get(symbol);
    if (raw == null) return null;
    final Map<String, dynamic> jsonMap =
        raw is String ? jsonDecode(raw) : Map<String, dynamic>.from(raw as Map);
    return HoldingModel.fromJson(jsonMap);
  }

  @override
  Future<void> saveHolding(HoldingModel holding) async {
    await _box.put(holding.symbol, jsonEncode(holding.toJson()));
  }

  @override
  Future<void> deleteHolding(String symbol) async {
    await _box.delete(symbol);
  }
}
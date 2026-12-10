import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/domain/repositories/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  final Box _walletBox;
  final Box _ordersBox;

  TradingRepositoryImpl({Box? walletBox, Box? ordersBox})
      : _walletBox = walletBox ?? Hive.box(AppConstants.walletBoxName),
        _ordersBox = ordersBox ?? Hive.box(AppConstants.ordersBoxName);

  @override
  Future<Money> getWalletBalance() async {
    final raw = _walletBox.get('balance');
    if (raw == null) {
      final initialMoney =
          Money.fromPaise(AppConstants.initialWalletBalancePaise);
      await updateWalletBalance(initialMoney);
      return initialMoney;
    }
    return Money.fromPaise(raw as int);
  }

  @override
  Future<void> updateWalletBalance(Money newBalance) async {
    await _walletBox.put('balance', newBalance.paise);
  }

  @override
  Future<List<OrderModel>> getOrderHistory() async {
    final rawData = _ordersBox.values.toList();
    final orders = rawData.map((e) {
      final Map<String, dynamic> jsonMap =
          e is String ? jsonDecode(e) : Map<String, dynamic>.from(e as Map);
      return OrderModel.fromJson(jsonMap);
    }).toList();

    // Sort orders by timestamp descending
    orders.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return orders;
  }

  @override
  Future<int> getTotalOrdersCount() async {
    return _ordersBox.length;
  }

  @override
  Future<List<OrderModel>> getPaginatedOrders({
    required int page,
    required int pageSize,
  }) async {
    final allOrders = await getOrderHistory();
    final startIndex = (page - 1) * pageSize;
    if (startIndex >= allOrders.length) {
      return [];
    }
    final endIndex = (startIndex + pageSize).clamp(0, allOrders.length);
    return allOrders.sublist(startIndex, endIndex);
  }

  @override
  Future<void> saveOrder(OrderModel order) async {
    await _ordersBox.put(order.id, jsonEncode(order.toJson()));
  }
}
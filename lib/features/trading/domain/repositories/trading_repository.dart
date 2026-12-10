import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';

abstract class TradingRepository {
  Future<Money> getWalletBalance();
  Future<void> updateWalletBalance(Money newBalance);
  Future<List<OrderModel>> getOrderHistory();
  Future<List<OrderModel>> getPaginatedOrders({
    required int page,
    required int pageSize,
  });
  Future<int> getTotalOrdersCount();
  Future<void> saveOrder(OrderModel order);
}
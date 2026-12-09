import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';

void main() {
  group('Trading and Portfolio Precision Tests', () {
    test('Holding average cost and current value math', () {
      // Buy 10 shares @ ₹ 2,450.00 (245000 paise)
      const holding = HoldingModel(
        symbol: 'RELIANCE',
        quantity: 10,
        totalInvestedPaise: 2450000, // ₹ 24,500.00
      );

      expect(holding.averageCost.paise, 245000); // ₹ 2,450.00

      // Market price rises to ₹ 2,600.00 (260000 paise)
      final currentVal = holding.calculateCurrentValue(260000);
      expect(currentVal.paise, 2600000); // ₹ 26,000.00

      final pnl = holding.calculatePnL(260000);
      expect(pnl.paise, 150000); // +₹ 1,500.00

      final pnlPercent = holding.calculatePnLPercentage(260000);
      expect(pnlPercent.toStringAsFixed(2), '6.12'); // (1500 / 24500) * 100 = 6.1224%
    });

    test('Order model serialization & value calculations', () {
      final order = OrderModel(
        id: 'o1',
        symbol: 'TCS',
        type: OrderType.buy,
        quantity: 5,
        executionPriceInPaise: 382000,
        totalAmountInPaise: 1910000, // ₹ 19,100.00
        timestamp: DateTime(2026, 3, 17, 10, 0),
        status: OrderStatus.executed,
      );

      expect(order.executionPrice.formatRupees(), '₹3,820.00');
      expect(order.totalAmount.formatRupees(), '₹19,100.00');

      final json = order.toJson();
      final recreated = OrderModel.fromJson(json);

      expect(recreated, equals(order));
    });

    test('Aggregate portfolio PnL equals sum of individual holding PnLs', () {
      const h1 = HoldingModel(
        symbol: 'RELIANCE',
        quantity: 10,
        totalInvestedPaise: 2450000, // ₹24,500
      );
      const h2 = HoldingModel(
        symbol: 'TCS',
        quantity: 5,
        totalInvestedPaise: 1910000, // ₹19,100
      );

      // Market LTPs: RELIANCE @ ₹2,500 (250000 paise), TCS @ ₹3,700 (370000 paise)
      final pnl1 = h1.calculatePnL(250000); // (25000 - 24500) = +₹500 (50000 paise)
      final pnl2 = h2.calculatePnL(370000); // (18500 - 19100) = -₹600 (-60000 paise)

      final totalPnL = pnl1 + pnl2;
      expect(totalPnL.paise, -10000); // -₹100.00 (-10000 paise)
    });
  });
}
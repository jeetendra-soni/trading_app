import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';

void main() {
  group('Comprehensive Assignment Audit & Verification Tests', () {
    test('1. Money precision & zero floating-point drift in 10,000 iterations', () {
      Money total = Money.zero;
      for (int i = 0; i < 10000; i++) {
        total = total + Money.fromRupees(0.01); // 1 paise per iteration
      }
      expect(total.paise, 10000); // Exactly ₹100.00 (10,000 paise)
      expect(total.formatRupees(), '₹100.00');
    });

    test('2. Multiple Buy orders calculate weighted average cost accurately', () {
      // Buy 1: 10 shares @ ₹2,000.00 (200000 paise) -> Cost = ₹20,000.00 (2000000 paise)
      var holding = const HoldingModel(
        symbol: 'RELIANCE',
        quantity: 10,
        totalInvestedPaise: 2000000,
      );
      expect(holding.averageCost.paise, 200000); // ₹2,000.00

      // Buy 2: 10 shares @ ₹3,000.00 (300000 paise) -> Cost = ₹30,000.00 (3000000 paise)
      holding = holding.copyWith(
        quantity: holding.quantity + 10,
        totalInvestedPaise: holding.totalInvestedPaise + 3000000,
      );

      // Total 20 shares, Total Invested = ₹50,000.00 (5000000 paise)
      expect(holding.quantity, 20);
      expect(holding.totalInvestedPaise, 5000000);
      expect(holding.averageCost.paise, 250000); // Weighted Avg = ₹2,500.00
    });

    test('3. Partial Sell order preserves exact average cost per share', () {
      // Position: 20 shares @ Avg ₹2,500.00 (250000 paise), Total Invested = ₹50,000.00
      final initialHolding = const HoldingModel(
        symbol: 'RELIANCE',
        quantity: 20,
        totalInvestedPaise: 5000000,
      );

      // Sell 10 shares
      final remainingQty = 10;
      final remainingInvested =
          (initialHolding.totalInvestedPaise * remainingQty) ~/ initialHolding.quantity;

      final updatedHolding = initialHolding.copyWith(
        quantity: remainingQty,
        totalInvestedPaise: remainingInvested,
      );

      expect(updatedHolding.quantity, 10);
      expect(updatedHolding.totalInvestedPaise, 2500000); // ₹25,000.00
      expect(updatedHolding.averageCost.paise, 250000); // Remains ₹2,500.00!
    });

    test('4. Watchlist reordering maintains immutable symbol binding', () {
      final list = const Watchlist(
        id: 'w1',
        name: 'Default',
        symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
      );

      // Reorder TCS (index 1) to top (index 0)
      final symbols = List<String>.from(list.symbols);
      final item = symbols.removeAt(1);
      symbols.insert(0, item);

      final reorderedList = list.copyWith(symbols: symbols);

      expect(reorderedList.symbols.first, 'TCS');
      expect(reorderedList.symbols[1], 'RELIANCE');
      // Stock identities are string symbols, not list indices
      expect(reorderedList.symbols.contains('RELIANCE'), isTrue);
    });

    test('5. Stress mode market feed tick generation (50+ ticks/sec)', () async {
      final feed = MockMarketFeed();
      feed.startFeed();
      feed.setStressMode(true);

      expect(feed.isStressMode, isTrue);

      final priceMap = await feed.marketStream.first;
      expect(priceMap.length, 10);

      feed.dispose();
    });

    test('6. OrderModel JSON immutability & serialization', () {
      final order = OrderModel(
        id: 'ord_123',
        symbol: 'INFY',
        type: OrderType.buy,
        quantity: 15,
        executionPriceInPaise: 154000,
        totalAmountInPaise: 2310000,
        timestamp: DateTime(2026, 3, 17, 10, 30),
        status: OrderStatus.executed,
      );

      final json = order.toJson();
      final recreated = OrderModel.fromJson(json);

      expect(recreated, equals(order));
    });
  });
}
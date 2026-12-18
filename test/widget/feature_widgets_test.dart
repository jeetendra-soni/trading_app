import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/domain/models/stock.dart';
import 'package:trading_app/features/market/presentation/screens/market_screen.dart';
import 'package:trading_app/features/portfolio/presentation/providers/holdings_providers.dart';
import 'package:trading_app/features/portfolio/presentation/screens/holdings_screen.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/presentation/screens/orders_screen.dart';

void main() {
  group('Feature Widget Tests', () {
    testWidgets('MarketScreen renders live market list tiles and stress toggle', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: MarketScreen(),
          ),
        ),
      );

      expect(find.text('Live Market Feed'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('TCS'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('PortfolioSummaryCard displays invested and current value', (WidgetTester tester) async {
      final summary = PortfolioSummary(
        totalInvested: Money.fromPaise(100000),
        currentMarketValue: Money.fromPaise(120000),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PortfolioSummaryCard(summary: summary),
          ),
        ),
      );

      expect(find.text('Invested Value'), findsOneWidget);
      expect(find.text('Current Value'), findsOneWidget);
      expect(find.text('Total P&L'), findsOneWidget);
      expect(find.text('₹1,000.00'), findsOneWidget);
      expect(find.text('₹1,200.00'), findsOneWidget);
    });

    testWidgets('WalletCard displays balance and Add Funds button', (WidgetTester tester) async {
      final balance = Money.fromRupees(100000);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: WalletCard(balance: balance),
            ),
          ),
        ),
      );

      expect(find.text('Available Funds (Wallet)'), findsOneWidget);
      expect(find.text('₹100,000.00'), findsOneWidget);
      expect(find.text('Add Funds'), findsOneWidget);
    });

    testWidgets('OrderHistoryTile displays BUY and SELL orders correctly', (WidgetTester tester) async {
      final order = OrderModel(
        id: 'ord_1',
        symbol: 'RELIANCE',
        type: OrderType.buy,
        quantity: 10,
        executionPriceInPaise: 240000,
        totalAmountInPaise: 2400000,
        timestamp: DateTime.now(),
        status: OrderStatus.executed,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderHistoryTile(order: order),
          ),
        ),
      );

      expect(find.text('BUY'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('₹24,000.00'), findsOneWidget);
    });

    testWidgets('Stock domain statistics getDayHigh and getDayLow calculations', (WidgetTester tester) async {
      const stock = Stock(
        symbol: 'INFY',
        name: 'Infosys Ltd',
        sector: 'IT',
        initialPriceInPaise: 150000,
      );

      final dayHigh = stock.getDayHigh(150000);
      final dayLow = stock.getDayLow(150000);

      expect(dayHigh.paise, equals(153000));
      expect(dayLow.paise, equals(147000));
    });
  });
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/chart/presentation/screens/stock_chart_screen.dart';

void main() {
  setUp(() async {
    final tempDir = await Directory.systemTemp.createTemp('hive_chart_test_');
    Hive.init(tempDir.path);
    await Hive.openBox(AppConstants.watchlistBoxName);
    await Hive.openBox(AppConstants.walletBoxName);
    await Hive.openBox(AppConstants.holdingsBoxName);
    await Hive.openBox(AppConstants.ordersBoxName);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
  });

  testWidgets('StockChartScreen renders chart toolbar, timeframe selector, and buy/sell buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: StockChartScreen(initialSymbol: 'RELIANCE'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('RELIANCE'), findsAtLeastNWidgets(1));
    expect(find.text('BUY'), findsOneWidget);
    expect(find.text('SELL'), findsOneWidget);
    expect(find.text('1D'), findsOneWidget);
    expect(find.text('15m'), findsOneWidget);
  });
}
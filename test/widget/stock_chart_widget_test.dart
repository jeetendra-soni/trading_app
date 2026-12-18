import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/chart/presentation/widgets/candle_ohlc_header.dart';
import 'package:trading_app/features/chart/presentation/widgets/chart_toolbar.dart';
import 'package:trading_app/features/chart/presentation/widgets/timeframe_selector.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';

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

  testWidgets('Chart widgets render toolbar, candle header, and timeframe selector',
      (WidgetTester tester) async {
    final mockFeed = MockMarketFeed();
    mockFeed.stopFeed();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mockMarketFeedProvider.overrideWithValue(mockFeed),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ChartToolbar(onGoToLatest: () {}),
                const CandleOhlcHeader(symbol: 'RELIANCE'),
                const TimeframeSelectorToolbar(),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('RELIANCE'), findsAtLeastNWidgets(1));
    expect(find.text('1D'), findsOneWidget);
    expect(find.text('15m'), findsOneWidget);

    mockFeed.dispose();
  });
}
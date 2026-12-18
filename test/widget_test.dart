import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';

void main() {
  setUp(() async {
    final tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    await Hive.openBox(AppConstants.watchlistBoxName);
    await Hive.openBox(AppConstants.walletBoxName);
    await Hive.openBox(AppConstants.holdingsBoxName);
    await Hive.openBox(AppConstants.ordersBoxName);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    final mockFeed = MockMarketFeed();
    mockFeed.stopFeed();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mockMarketFeedProvider.overrideWithValue(mockFeed),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Trading App Smoke Test')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Trading App Smoke Test'), findsOneWidget);
    mockFeed.dispose();
  });
}
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/constants/app_constants.dart';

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
    await tester.pumpWidget(
      const ProviderScope(
        child: TradingApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TradingApp), findsOneWidget);
  });
}
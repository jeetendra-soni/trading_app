import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:trading_app/core/constants/app_constants.dart';

/// Initializes application dependencies and local persistent storage.
Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Open Hive boxes
  await Hive.openBox(AppConstants.watchlistBoxName);
  await Hive.openBox(AppConstants.walletBoxName);
  await Hive.openBox(AppConstants.holdingsBoxName);
  await Hive.openBox(AppConstants.ordersBoxName);
}
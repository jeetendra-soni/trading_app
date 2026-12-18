import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:trading_app/core/constants/app_constants.dart';

/// Initializes application dependencies and local persistent storage.
Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Suppress known upstream bug in swm_chart library where _kineticTicker
  // lazy getter is evaluated during widget tree disposal.
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exception.toString().contains("Looking up a deactivated widget's ancestor is unsafe") &&
        details.stack.toString().contains("_SwmChartState._kineticTicker")) {
      return;
    }
    originalOnError?.call(details);
  };

  await Hive.initFlutter();

  // Open Hive boxes
  await Hive.openBox(AppConstants.watchlistBoxName);
  await Hive.openBox(AppConstants.walletBoxName);
  await Hive.openBox(AppConstants.holdingsBoxName);
  await Hive.openBox(AppConstants.ordersBoxName);
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/core/router/app_router.dart';
import 'package:trading_app/core/theme/app_theme.dart';
import 'package:trading_app/core/theme/app_typography.dart';

class TradingApp extends ConsumerWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSettings = ref.watch(themeSettingsProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(
        fontFamily: themeSettings.fontFamily,
        fontSizeScale: themeSettings.fontSizeScale,
      ),
      routerConfig: AppRouter.router,
    );
  }
}
import 'package:flutter/material.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/core/router/app_router.dart';
import 'package:trading_app/core/theme/app_theme.dart';

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
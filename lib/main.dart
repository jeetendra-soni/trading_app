import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/bootstrap.dart';

void main() async {
  await bootstrapApp();
  runApp(
    const ProviderScope(
      child: TradingApp(),
    ),
  );
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';

class ChartIndicatorNotifier
    extends StateNotifier<List<ChartIndicatorConfig>> {
  ChartIndicatorNotifier() : super(ChartIndicatorConfig.defaultIndicators);

  void toggleIndicator(String id) {
    state = state.map((ind) {
      if (ind.id == id) {
        return ind.copyWith(isEnabled: !ind.isEnabled);
      }
      return ind;
    }).toList();
  }

  void updateIndicatorConfig(
      String id, Map<String, dynamic> newParams, Color? primaryColor) {
    state = state.map((ind) {
      if (ind.id == id) {
        return ind.copyWith(
          parameters: newParams,
          primaryColor: primaryColor ?? ind.primaryColor,
        );
      }
      return ind;
    }).toList();
  }
}

final chartIndicatorProvider =
    StateNotifierProvider<ChartIndicatorNotifier, List<ChartIndicatorConfig>>(
        (ref) {
  return ChartIndicatorNotifier();
});
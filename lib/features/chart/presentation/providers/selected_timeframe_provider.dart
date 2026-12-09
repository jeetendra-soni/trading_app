import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/chart/domain/models/chart_timeframe.dart';

class SelectedTimeframeNotifier extends StateNotifier<ChartTimeframe> {
  SelectedTimeframeNotifier() : super(ChartTimeframe.m1); // Default to 1 Minute

  void selectTimeframe(ChartTimeframe timeframe) {
    state = timeframe;
  }
}

final selectedTimeframeProvider =
    StateNotifierProvider<SelectedTimeframeNotifier, ChartTimeframe>((ref) {
  return SelectedTimeframeNotifier();
});
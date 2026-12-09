import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/chart/domain/models/chart_settings.dart';

class ChartSettingsNotifier extends StateNotifier<ChartSettings> {
  ChartSettingsNotifier() : super(const ChartSettings());

  void toggleGridLines() {
    state = state.copyWith(showGridLines: !state.showGridLines);
  }

  void toggleVolume() {
    state = state.copyWith(showVolume: !state.showVolume);
  }

  void toggleCrosshair() {
    state = state.copyWith(showCrosshair: !state.showCrosshair);
  }

  void toggleAutoScroll() {
    state = state.copyWith(autoScrollToLatest: !state.autoScrollToLatest);
  }

  void updateColors({Color? bullishColor, Color? bearishColor}) {
    state = state.copyWith(
      bullishColor: bullishColor ?? state.bullishColor,
      bearishColor: bearishColor ?? state.bearishColor,
    );
  }

  void resetSettings() {
    state = const ChartSettings();
  }
}

final chartSettingsProvider =
    StateNotifierProvider<ChartSettingsNotifier, ChartSettings>((ref) {
  return ChartSettingsNotifier();
});
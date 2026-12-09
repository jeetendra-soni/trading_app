import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';

class ChartSettings extends Equatable {
  final bool showGridLines;
  final bool showVolume;
  final bool showCrosshair;
  final bool autoScrollToLatest;
  final Color bullishColor;
  final Color bearishColor;
  final int pricePrecision; // Decimal places for currency display

  const ChartSettings({
    this.showGridLines = true,
    this.showVolume = true,
    this.showCrosshair = true,
    this.autoScrollToLatest = true,
    this.bullishColor = AppColors.gainGreen,
    this.bearishColor = AppColors.lossRed,
    this.pricePrecision = 2,
  });

  ChartSettings copyWith({
    bool? showGridLines,
    bool? showVolume,
    bool? showCrosshair,
    bool? autoScrollToLatest,
    Color? bullishColor,
    Color? bearishColor,
    int? pricePrecision,
  }) {
    return ChartSettings(
      showGridLines: showGridLines ?? this.showGridLines,
      showVolume: showVolume ?? this.showVolume,
      showCrosshair: showCrosshair ?? this.showCrosshair,
      autoScrollToLatest: autoScrollToLatest ?? this.autoScrollToLatest,
      bullishColor: bullishColor ?? this.bullishColor,
      bearishColor: bearishColor ?? this.bearishColor,
      pricePrecision: pricePrecision ?? this.pricePrecision,
    );
  }

  @override
  List<Object?> get props => [
        showGridLines,
        showVolume,
        showCrosshair,
        autoScrollToLatest,
        bullishColor,
        bearishColor,
        pricePrecision,
      ];
}
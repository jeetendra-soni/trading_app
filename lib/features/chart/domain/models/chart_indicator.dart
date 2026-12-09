import 'package:flutter/material.dart';

enum IndicatorType {
  sma,
  ema,
  rsi,
  macd,
  bollingerBands,
  volume,
}

enum IndicatorPanelPosition {
  overlayOnPrice,
  subChartPanel,
  volumeSection,
}

class ChartIndicatorConfig {
  final String id;
  final String name;
  final IndicatorType type;
  final IndicatorPanelPosition position;
  final Map<String, dynamic> parameters;
  final bool isEnabled;
  final Color primaryColor;
  final Color? secondaryColor;

  const ChartIndicatorConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    required this.parameters,
    this.isEnabled = true,
    required this.primaryColor,
    this.secondaryColor,
  });

  ChartIndicatorConfig copyWith({
    String? id,
    String? name,
    IndicatorType? type,
    IndicatorPanelPosition? position,
    Map<String, dynamic>? parameters,
    bool? isEnabled,
    Color? primaryColor,
    Color? secondaryColor,
  }) {
    return ChartIndicatorConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      position: position ?? this.position,
      parameters: parameters ?? Map.from(this.parameters),
      isEnabled: isEnabled ?? this.isEnabled,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
    );
  }

  static List<ChartIndicatorConfig> get defaultIndicators => [
        const ChartIndicatorConfig(
          id: 'ind_volume',
          name: 'Volume Bars',
          type: IndicatorType.volume,
          position: IndicatorPanelPosition.volumeSection,
          parameters: {},
          isEnabled: true,
          primaryColor: Colors.blueAccent,
        ),
        const ChartIndicatorConfig(
          id: 'ind_sma20',
          name: 'SMA 20',
          type: IndicatorType.sma,
          position: IndicatorPanelPosition.overlayOnPrice,
          parameters: {'period': 20},
          isEnabled: true,
          primaryColor: Colors.amber,
        ),
        const ChartIndicatorConfig(
          id: 'ind_sma50',
          name: 'SMA 50',
          type: IndicatorType.sma,
          position: IndicatorPanelPosition.overlayOnPrice,
          parameters: {'period': 50},
          isEnabled: false,
          primaryColor: Colors.blue,
        ),
        const ChartIndicatorConfig(
          id: 'ind_ema20',
          name: 'EMA 20',
          type: IndicatorType.ema,
          position: IndicatorPanelPosition.overlayOnPrice,
          parameters: {'period': 20},
          isEnabled: false,
          primaryColor: Colors.purpleAccent,
        ),
        const ChartIndicatorConfig(
          id: 'ind_ema50',
          name: 'EMA 50',
          type: IndicatorType.ema,
          position: IndicatorPanelPosition.overlayOnPrice,
          parameters: {'period': 50},
          isEnabled: false,
          primaryColor: Colors.deepOrangeAccent,
        ),
        const ChartIndicatorConfig(
          id: 'ind_bb20',
          name: 'Bollinger Bands (20, 2)',
          type: IndicatorType.bollingerBands,
          position: IndicatorPanelPosition.overlayOnPrice,
          parameters: {'period': 20, 'stdDev': 2.0},
          isEnabled: false,
          primaryColor: Colors.cyan,
          secondaryColor: Colors.cyanAccent,
        ),
        const ChartIndicatorConfig(
          id: 'ind_rsi14',
          name: 'RSI 14',
          type: IndicatorType.rsi,
          position: IndicatorPanelPosition.subChartPanel,
          parameters: {'period': 14},
          isEnabled: true,
          primaryColor: Colors.purple,
        ),
        const ChartIndicatorConfig(
          id: 'ind_macd',
          name: 'MACD (12, 26, 9)',
          type: IndicatorType.macd,
          position: IndicatorPanelPosition.subChartPanel,
          parameters: {'fast': 12, 'slow': 26, 'signal': 9},
          isEnabled: false,
          primaryColor: Colors.lightBlue,
          secondaryColor: Colors.redAccent,
        ),
      ];
}
import 'package:equatable/equatable.dart';

/// Holds calculated output for technical indicators aligned with a candle timestamp.
class IndicatorValue extends Equatable {
  final double? primaryValue;
  final double? secondaryValue;
  final double? tertiaryValue;

  const IndicatorValue({
    this.primaryValue,
    this.secondaryValue,
    this.tertiaryValue,
  });

  static const IndicatorValue empty = IndicatorValue();

  /// SMA / EMA / RSI value getter
  double? get value => primaryValue;

  /// MACD getters
  double? get macdLine => primaryValue;
  double? get macdSignal => secondaryValue;
  double? get macdHistogram => tertiaryValue;

  /// Bollinger Bands getters
  double? get bbUpper => primaryValue;
  double? get bbMiddle => secondaryValue;
  double? get bbLower => tertiaryValue;

  @override
  List<Object?> get props => [primaryValue, secondaryValue, tertiaryValue];
}
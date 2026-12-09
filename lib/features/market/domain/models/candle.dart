import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

/// Represents a single OHLC (Open, High, Low, Close) Japanese Candlestick bar.
class Candle extends Equatable {
  final int openInPaise;
  final int highInPaise;
  final int lowInPaise;
  final int closeInPaise;
  final int volume;
  final DateTime timestamp;

  const Candle({
    required this.openInPaise,
    required this.highInPaise,
    required this.lowInPaise,
    required this.closeInPaise,
    required this.volume,
    required this.timestamp,
  });

  Money get open => Money.fromPaise(openInPaise);
  Money get high => Money.fromPaise(highInPaise);
  Money get low => Money.fromPaise(lowInPaise);
  Money get close => Money.fromPaise(closeInPaise);

  bool get isBullish => closeInPaise >= openInPaise;

  Map<String, dynamic> toJson() => {
        'openInPaise': openInPaise,
        'highInPaise': highInPaise,
        'lowInPaise': lowInPaise,
        'closeInPaise': closeInPaise,
        'volume': volume,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Candle.fromJson(Map<String, dynamic> json) => Candle(
        openInPaise: json['openInPaise'] as int,
        highInPaise: json['highInPaise'] as int,
        lowInPaise: json['lowInPaise'] as int,
        closeInPaise: json['closeInPaise'] as int,
        volume: json['volume'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  @override
  List<Object?> get props => [
        openInPaise,
        highInPaise,
        lowInPaise,
        closeInPaise,
        volume,
        timestamp,
      ];
}
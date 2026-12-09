import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

enum TickDirection { up, down, flat }

/// Represents a single live tick update for a stock symbol.
class TickerData extends Equatable {
  final String symbol;
  final int ltpInPaise;
  final int previousCloseInPaise;
  final DateTime timestamp;
  final TickDirection tickDirection;

  const TickerData({
    required this.symbol,
    required this.ltpInPaise,
    required this.previousCloseInPaise,
    required this.timestamp,
    this.tickDirection = TickDirection.flat,
  });

  Money get ltp => Money.fromPaise(ltpInPaise);
  Money get previousClose => Money.fromPaise(previousCloseInPaise);

  int get changeInPaise => ltpInPaise - previousCloseInPaise;
  Money get change => Money.fromPaise(changeInPaise);

  double get changePercent {
    if (previousCloseInPaise == 0) return 0.0;
    return (changeInPaise / previousCloseInPaise) * 100.0;
  }

  bool get isPositive => changeInPaise > 0;
  bool get isNegative => changeInPaise < 0;

  TickerData copyWith({
    String? symbol,
    int? ltpInPaise,
    int? previousCloseInPaise,
    DateTime? timestamp,
    TickDirection? tickDirection,
  }) {
    return TickerData(
      symbol: symbol ?? this.symbol,
      ltpInPaise: ltpInPaise ?? this.ltpInPaise,
      previousCloseInPaise: previousCloseInPaise ?? this.previousCloseInPaise,
      timestamp: timestamp ?? this.timestamp,
      tickDirection: tickDirection ?? this.tickDirection,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'ltpInPaise': ltpInPaise,
        'previousCloseInPaise': previousCloseInPaise,
        'timestamp': timestamp.toIso8601String(),
        'tickDirection': tickDirection.name,
      };

  factory TickerData.fromJson(Map<String, dynamic> json) => TickerData(
        symbol: json['symbol'] as String,
        ltpInPaise: json['ltpInPaise'] as int,
        previousCloseInPaise: json['previousCloseInPaise'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
        tickDirection: TickDirection.values.byName(
          json['tickDirection'] as String? ?? 'flat',
        ),
      );

  @override
  List<Object?> get props => [
        symbol,
        ltpInPaise,
        previousCloseInPaise,
        timestamp,
        tickDirection,
      ];
}
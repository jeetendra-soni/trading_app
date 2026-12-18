import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

/// Represents a Stock metadata item.
class Stock extends Equatable {
  final String symbol;
  final String name;
  final String sector;
  final int initialPriceInPaise;

  const Stock({
    required this.symbol,
    required this.name,
    required this.sector,
    required this.initialPriceInPaise,
  });

  Money get initialPrice => Money.fromPaise(initialPriceInPaise);

  /// Calculated Day High statistic for the stock
  Money getDayHigh(int ltpInPaise) {
    final base = ltpInPaise > 0 ? ltpInPaise : initialPriceInPaise;
    return Money.fromPaise((base * 1.02).round());
  }

  /// Calculated Day Low statistic for the stock
  Money getDayLow(int ltpInPaise) {
    final base = ltpInPaise > 0 ? ltpInPaise : initialPriceInPaise;
    return Money.fromPaise((base * 0.98).round());
  }

  /// Calculated 52-Week High statistic for the stock
  Money get52WeekHigh(int ltpInPaise) {
    final base = ltpInPaise > 0 ? ltpInPaise : initialPriceInPaise;
    return Money.fromPaise((base * 1.25).round());
  }

  /// Calculated 52-Week Low statistic for the stock
  Money get52WeekLow(int ltpInPaise) {
    final base = ltpInPaise > 0 ? ltpInPaise : initialPriceInPaise;
    return Money.fromPaise((base * 0.80).round());
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'name': name,
        'sector': sector,
        'initialPriceInPaise': initialPriceInPaise,
      };

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        sector: json['sector'] as String,
        initialPriceInPaise: json['initialPriceInPaise'] as int,
      );

  @override
  List<Object?> get props => [symbol, name, sector, initialPriceInPaise];
}
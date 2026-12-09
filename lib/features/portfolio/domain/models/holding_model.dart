import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

/// Represents a stock holding in user's portfolio.
class HoldingModel extends Equatable {
  final String symbol;
  final int quantity;
  final int totalInvestedPaise;

  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.totalInvestedPaise,
  });

  Money get totalInvested => Money.fromPaise(totalInvestedPaise);

  /// Average cost per share rounded to nearest paise
  Money get averageCost {
    if (quantity == 0) return Money.zero;
    return Money.fromPaise((totalInvestedPaise / quantity).round());
  }

  /// Calculates total current value at given LTP in paise
  Money calculateCurrentValue(int ltpInPaise) {
    return Money.fromPaise(quantity * ltpInPaise);
  }

  /// Calculates total PnL money at given LTP in paise
  Money calculatePnL(int ltpInPaise) {
    final currentVal = quantity * ltpInPaise;
    return Money.fromPaise(currentVal - totalInvestedPaise);
  }

  /// Calculates PnL percentage at given LTP in paise
  double calculatePnLPercentage(int ltpInPaise) {
    if (totalInvestedPaise == 0) return 0.0;
    final pnlPaise = (quantity * ltpInPaise) - totalInvestedPaise;
    return (pnlPaise / totalInvestedPaise) * 100.0;
  }

  HoldingModel copyWith({
    String? symbol,
    int? quantity,
    int? totalInvestedPaise,
  }) {
    return HoldingModel(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      totalInvestedPaise: totalInvestedPaise ?? this.totalInvestedPaise,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'totalInvestedPaise': totalInvestedPaise,
      };

  factory HoldingModel.fromJson(Map<String, dynamic> json) => HoldingModel(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        totalInvestedPaise: json['totalInvestedPaise'] as int,
      );

  @override
  List<Object?> get props => [symbol, quantity, totalInvestedPaise];
}
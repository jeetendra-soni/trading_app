import 'package:equatable/equatable.dart';
import 'package:trading_app/core/money/money.dart';

enum OrderType { buy, sell }

enum OrderStatus { executed, failed }

/// Represents an executed or recorded stock order.
class OrderModel extends Equatable {
  final String id;
  final String symbol;
  final OrderType type;
  final int quantity;
  final int executionPriceInPaise;
  final int totalAmountInPaise;
  final DateTime timestamp;
  final OrderStatus status;

  const OrderModel({
    required this.id,
    required this.symbol,
    required this.type,
    required this.quantity,
    required this.executionPriceInPaise,
    required this.totalAmountInPaise,
    required this.timestamp,
    required this.status,
  });

  Money get executionPrice => Money.fromPaise(executionPriceInPaise);
  Money get totalAmount => Money.fromPaise(totalAmountInPaise);

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'type': type.name,
        'quantity': quantity,
        'executionPriceInPaise': executionPriceInPaise,
        'totalAmountInPaise': totalAmountInPaise,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        type: OrderType.values.byName(json['type'] as String),
        quantity: json['quantity'] as int,
        executionPriceInPaise: json['executionPriceInPaise'] as int,
        totalAmountInPaise: json['totalAmountInPaise'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
        status: OrderStatus.values.byName(json['status'] as String),
      );

  @override
  List<Object?> get props => [
        id,
        symbol,
        type,
        quantity,
        executionPriceInPaise,
        totalAmountInPaise,
        timestamp,
        status,
      ];
}
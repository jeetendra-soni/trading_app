import 'package:equatable/equatable.dart';

/// Immutable representation of money stored in integer paise.
/// 1 INR = 100 Paise.
/// Prevents floating-point rounding errors in financial transactions.
class Money extends Equatable implements Comparable<Money> {
  final int paise;

  const Money._(this.paise);

  /// Create Money from integer paise.
  factory Money.fromPaise(int paise) => Money._(paise);

  /// Create Money from double rupees (rounded to nearest integer paise).
  factory Money.fromRupees(double rupees) => Money._((rupees * 100).round());

  /// Zero money instance.
  static const Money zero = Money._(0);

  /// Convert paise to rupees as double for ratio calculations.
  double get toRupees => paise / 100.0;

  /// Money addition
  Money operator +(Money other) => Money._(paise + other.paise);

  /// Money subtraction
  Money operator -(Money other) => Money._(paise - other.paise);

  /// Money multiplication by integer scalar or quantity
  Money operator *(num factor) => Money._((paise * factor).round());

  /// Money division by scalar returning Money
  Money operator /(num divisor) {
    if (divisor == 0) throw ArgumentError('Cannot divide money by zero');
    return Money._((paise / divisor).round());
  }

  /// Comparison helpers
  bool get isNegative => paise < 0;
  bool get isZero => paise == 0;
  bool get isPositive => paise > 0;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object?> get props => [paise];

  @override
  String toString() => formatRupees();

  /// Formats money cleanly as `₹1,234.50` or `-₹1,234.50`
  String formatRupees({bool showSymbol = true, bool showSign = false}) {
    final absPaise = paise.abs();
    final rupeesPart = absPaise ~/ 100;
    final paisePart = absPaise % 100;

    final formattedRupees = _formatWithCommas(rupeesPart);
    final formattedPaise = paisePart.toString().padLeft(2, '0');

    final signStr = paise < 0
        ? '-'
        : (showSign && paise > 0 ? '+' : '');
    final symbolStr = showSymbol ? '₹' : '';

    return '$signStr$symbolStr$formattedRupees.$formattedPaise';
  }

  static String _formatWithCommas(int number) {
    final str = number.toString();
    if (str.length <= 3) return str;

    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
      count++;
    }
    return buffer.toString().split('').reversed.join('');
  }
}
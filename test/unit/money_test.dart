import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';

void main() {
  group('Money Financial Precision Tests', () {
    test('creates Money correctly from paise and rupees', () {
      final m1 = Money.fromPaise(245050);
      expect(m1.paise, 245050);
      expect(m1.toRupees, 2450.50);

      final m2 = Money.fromRupees(2450.50);
      expect(m2.paise, 245050);
    });

    test('formats rupees correctly with Indian formatting', () {
      final m = Money.fromPaise(100000000); // 10 Lakhs (1,000,000.00)
      expect(m.formatRupees(), '₹1,000,000.00');

      final negative = Money.fromPaise(-123450);
      expect(negative.formatRupees(), '-₹1,234.50');
    });

    test('arithmetic operations preserve exact integer paise', () {
      final m1 = Money.fromPaise(10050); // ₹100.50
      final m2 = Money.fromPaise(4950);  // ₹49.50

      expect((m1 + m2).paise, 15000); // ₹150.00
      expect((m1 - m2).paise, 5100);  // ₹51.00

      final totalValue = m1 * 10; // 10 units @ 100.50
      expect(totalValue.paise, 100500); // ₹1,005.00
    });

    test('no floating point drift in repetitive additions', () {
      Money total = Money.zero;
      for (int i = 0; i < 10; i++) {
        total = total + Money.fromRupees(0.10);
      }
      expect(total.paise, 100); // Exactly ₹1.00 (100 paise), not 0.99999999
      expect(total.toRupees, 1.00);
    });
  });
}
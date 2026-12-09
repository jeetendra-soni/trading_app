import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';

void main() {
  group('Watchlist Domain Tests', () {
    test('watchlist copyWith modifies properties correctly', () {
      final list = const Watchlist(
        id: 'w1',
        name: 'My Watchlist',
        symbols: ['RELIANCE', 'TCS'],
      );

      final updated = list.copyWith(name: 'Updated Name');
      expect(updated.id, 'w1');
      expect(updated.name, 'Updated Name');
      expect(updated.symbols, ['RELIANCE', 'TCS']);
    });

    test('reordering stocks updates list order preserving symbols', () {
      final symbols = ['RELIANCE', 'TCS', 'INFY', 'SBIN'];
      
      // Move RELIANCE (index 0) to index 2
      final oldIndex = 0;
      var newIndex = 2;
      
      final updated = List<String>.from(symbols);
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = updated.removeAt(oldIndex);
      updated.insert(newIndex, item);

      expect(updated, ['TCS', 'RELIANCE', 'INFY', 'SBIN']);
    });

    test('toJson and fromJson serialize watchlist accurately', () {
      final list = const Watchlist(
        id: 'w100',
        name: 'Tech Stocks',
        symbols: ['TCS', 'INFY'],
      );

      final json = list.toJson();
      final recreated = Watchlist.fromJson(json);

      expect(recreated, equals(list));
    });
  });
}
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final Box _box;

  WatchlistRepositoryImpl([Box? box])
      : _box = box ?? Hive.box(AppConstants.watchlistBoxName);

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final rawData = _box.values.toList();
    if (rawData.isEmpty) {
      final defaultList = [
        const Watchlist(
          id: 'w_default',
          name: 'Watchlist 1',
          symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'],
        ),
        const Watchlist(
          id: 'w_banking',
          name: 'Banking Stocks',
          symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK'],
        ),
      ];

      for (final w in defaultList) {
        await saveWatchlist(w);
      }
      return defaultList;
    }

    return rawData.map((e) {
      final Map<String, dynamic> jsonMap =
          e is String ? jsonDecode(e) : Map<String, dynamic>.from(e as Map);
      return Watchlist.fromJson(jsonMap);
    }).toList();
  }

  @override
  Future<void> saveWatchlist(Watchlist watchlist) async {
    await _box.put(watchlist.id, jsonEncode(watchlist.toJson()));
  }

  @override
  Future<void> deleteWatchlist(String watchlistId) async {
    await _box.delete(watchlistId);
  }

  @override
  Future<void> reorderStocks(
      String watchlistId, int oldIndex, int newIndex) async {
    final raw = _box.get(watchlistId);
    if (raw == null) return;

    final Map<String, dynamic> jsonMap =
        raw is String ? jsonDecode(raw) : Map<String, dynamic>.from(raw as Map);
    final watchlist = Watchlist.fromJson(jsonMap);

    final updatedSymbols = List<String>.from(watchlist.symbols);
    var targetIndex = newIndex;
    if (oldIndex < targetIndex) {
      targetIndex -= 1;
    }
    final item = updatedSymbols.removeAt(oldIndex);
    updatedSymbols.insert(targetIndex, item);

    final updated = watchlist.copyWith(symbols: updatedSymbols);
    await saveWatchlist(updated);
  }
}
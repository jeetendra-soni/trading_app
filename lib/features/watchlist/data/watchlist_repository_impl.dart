import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:trading_app/core/constants/app_constants.dart';
import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final Box _box;

  WatchlistRepositoryImpl([Box? box])
      : _box = box ?? Hive.box(AppConstants.watchlistBoxName);

  static const String _activeIdKey = '_active_watchlist_id';

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final rawData = _box.values.where((e) => e != _box.get(_activeIdKey)).toList();
    final keys = _box.keys.toList();
    final watchlists = <Watchlist>[];

    for (final key in keys) {
      if (key == _activeIdKey) continue;
      final val = _box.get(key);
      if (val != null) {
        final Map<String, dynamic> jsonMap =
            val is String ? jsonDecode(val) : Map<String, dynamic>.from(val as Map);
        watchlists.add(Watchlist.fromJson(jsonMap));
      }
    }

    if (watchlists.isEmpty && rawData.isEmpty) {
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

    return watchlists;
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

  @override
  Future<String?> getActiveWatchlistId() async {
    return _box.get(_activeIdKey) as String?;
  }

  @override
  Future<void> saveActiveWatchlistId(String id) async {
    await _box.put(_activeIdKey, id);
  }
}
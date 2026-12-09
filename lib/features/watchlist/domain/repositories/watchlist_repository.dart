import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<Watchlist>> getWatchlists();
  Future<void> saveWatchlist(Watchlist watchlist);
  Future<void> deleteWatchlist(String watchlistId);
  Future<void> reorderStocks(String watchlistId, int oldIndex, int newIndex);
  Future<String?> getActiveWatchlistId();
  Future<void> saveActiveWatchlistId(String id);
}
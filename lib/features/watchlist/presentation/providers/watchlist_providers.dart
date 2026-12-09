import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository_impl.dart';
import 'package:trading_app/features/watchlist/domain/models/watchlist.dart';
import 'package:trading_app/features/watchlist/domain/repositories/watchlist_repository.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return WatchlistRepositoryImpl();
});

class WatchlistState {
  final List<Watchlist> watchlists;
  final String activeWatchlistId;
  final bool isLoading;

  const WatchlistState({
    required this.watchlists,
    required this.activeWatchlistId,
    this.isLoading = false,
  });

  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    return watchlists.firstWhere(
      (w) => w.id == activeWatchlistId,
      orElse: () => watchlists.first,
    );
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? activeWatchlistId,
    bool? isLoading,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final WatchlistRepository _repository;

  WatchlistNotifier(this._repository)
      : super(const WatchlistState(watchlists: [], activeWatchlistId: '')) {
    loadWatchlists();
  }

  Future<void> loadWatchlists() async {
    state = state.copyWith(isLoading: true);
    final lists = await _repository.getWatchlists();
    final savedActiveId = await _repository.getActiveWatchlistId();
    final activeId = (savedActiveId != null && lists.any((w) => w.id == savedActiveId))
        ? savedActiveId
        : (lists.isNotEmpty ? lists.first.id : '');

    state = WatchlistState(
      watchlists: lists,
      activeWatchlistId: activeId,
      isLoading: false,
    );
  }

  void setActiveWatchlist(String id) {
    _repository.saveActiveWatchlistId(id);
    state = state.copyWith(activeWatchlistId: id);
  }

  Future<void> createWatchlist(String name) async {
    final newId = 'w_${DateTime.now().millisecondsSinceEpoch}';
    final newWatchlist = Watchlist(
      id: newId,
      name: name.trim().isEmpty ? 'New Watchlist' : name.trim(),
      symbols: [],
    );
    await _repository.saveWatchlist(newWatchlist);
    await _repository.saveActiveWatchlistId(newId);
    final updatedLists = [...state.watchlists, newWatchlist];
    state = state.copyWith(
      watchlists: updatedLists,
      activeWatchlistId: newId,
    );
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final updated = state.watchlists[index].copyWith(name: newName.trim());
    await _repository.saveWatchlist(updated);

    final updatedLists = List<Watchlist>.from(state.watchlists);
    updatedLists[index] = updated;
    state = state.copyWith(watchlists: updatedLists);
  }

  Future<void> deleteWatchlist(String id) async {
    if (state.watchlists.length <= 1) return; // Prevent deleting last watchlist

    await _repository.deleteWatchlist(id);
    final updatedLists = state.watchlists.where((w) => w.id != id).toList();
    final nextActiveId = updatedLists.isNotEmpty ? updatedLists.first.id : '';
    await _repository.saveActiveWatchlistId(nextActiveId);

    state = state.copyWith(
      watchlists: updatedLists,
      activeWatchlistId: nextActiveId,
    );
  }

  Future<void> addStockToActive(String symbol) async {
    final active = state.activeWatchlist;
    if (active == null || active.symbols.contains(symbol)) return;

    final updatedSymbols = [...active.symbols, symbol];
    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);
    await _repository.saveWatchlist(updatedWatchlist);

    final updatedLists = state.watchlists.map((w) {
      return w.id == active.id ? updatedWatchlist : w;
    }).toList();

    state = state.copyWith(watchlists: updatedLists);
  }

  Future<void> removeStockFromActive(String symbol) async {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedSymbols = active.symbols.where((s) => s != symbol).toList();
    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);
    await _repository.saveWatchlist(updatedWatchlist);

    final updatedLists = state.watchlists.map((w) {
      return w.id == active.id ? updatedWatchlist : w;
    }).toList();

    state = state.copyWith(watchlists: updatedLists);
  }

  Future<void> reorderActiveWatchlist(int oldIndex, int newIndex) async {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedSymbols = List<String>.from(active.symbols);
    var targetIndex = newIndex;
    if (oldIndex < targetIndex) {
      targetIndex -= 1;
    }
    final item = updatedSymbols.removeAt(oldIndex);
    updatedSymbols.insert(targetIndex, item);

    final updatedWatchlist = active.copyWith(symbols: updatedSymbols);
    await _repository.saveWatchlist(updatedWatchlist);

    final updatedLists = state.watchlists.map((w) {
      return w.id == active.id ? updatedWatchlist : w;
    }).toList();

    state = state.copyWith(watchlists: updatedLists);
  }
}

final watchlistNotifierProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  final repo = ref.watch(watchlistRepositoryProvider);
  return WatchlistNotifier(repo);
});
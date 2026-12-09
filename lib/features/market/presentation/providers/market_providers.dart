import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/features/market/data/market_repository_impl.dart';
import 'package:trading_app/features/market/data/mock_market_feed.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';
import 'package:trading_app/features/market/domain/repositories/market_repository.dart';

/// Singleton mock market feed instance
final mockMarketFeedProvider = Provider<MockMarketFeed>((ref) {
  final feed = MockMarketFeed();
  feed.startFeed();
  ref.onDispose(() => feed.dispose());
  return feed;
});

/// Market Repository Provider
final marketRepositoryProvider = Provider<MarketRepository>((ref) {
  final feed = ref.watch(mockMarketFeedProvider);
  return MarketRepositoryImpl(feed);
});

/// Central Market Stream Provider emitting map of all current prices
final marketStreamProvider = StreamProvider<Map<String, TickerData>>((ref) {
  final repo = ref.watch(marketRepositoryProvider);
  return repo.getMarketStream();
});

/// Symbol-scoped Ticker Provider using fine-grained selection.
/// Only rebuilds widgets listening to this specific stock symbol.
final tickerProvider = Provider.family<TickerData?, String>((ref, symbol) {
  final streamState = ref.watch(marketStreamProvider);
  final repo = ref.read(marketRepositoryProvider);

  return streamState.maybeWhen(
    data: (priceMap) => priceMap[symbol] ?? repo.getLatestPrice(symbol),
    orElse: () => repo.getLatestPrice(symbol),
  );
});

/// Symbol and Timeframe scoped Japanese Candlestick chart provider
final stockCandlesProvider =
    Provider.family<List<Candle>, String>((ref, symbolWithTf) {
  ref.watch(marketStreamProvider); // Re-evaluate when ticks arrive
  final repo = ref.read(marketRepositoryProvider);

  final parts = symbolWithTf.split(':');
  final symbol = parts.first;
  final timeframe = parts.length > 1 ? parts[1] : '1D';

  return repo.getCandles(symbol, timeframe);
});

/// Stress Mode State Provider
class StressModeNotifier extends StateNotifier<bool> {
  final MarketRepository _repository;

  StressModeNotifier(this._repository) : super(_repository.isStressMode());

  void toggleStressMode() {
    final nextState = !state;
    _repository.setStressMode(nextState);
    state = nextState;
  }
}

final stressModeProvider =
    StateNotifierProvider<StressModeNotifier, bool>((ref) {
  final repo = ref.watch(marketRepositoryProvider);
  return StressModeNotifier(repo);
});
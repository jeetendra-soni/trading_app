import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:trading_app/features/trading/presentation/providers/trading_providers.dart';

enum HoldingSortOption {
  pnlDescending,
  symbolAscending,
  currentValueDescending,
}

/// Holdings List Notifier
final holdingsListNotifierProvider =
    StateNotifierProvider<HoldingsListNotifier, AsyncValue<List<HoldingModel>>>(
        (ref) {
  final repo = ref.watch(holdingsRepositoryProvider);
  return HoldingsListNotifier(repo);
});

class HoldingsListNotifier
    extends StateNotifier<AsyncValue<List<HoldingModel>>> {
  final HoldingsRepository _repository;

  HoldingsListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadHoldings();
  }

  Future<void> loadHoldings() async {
    try {
      final holdings = await _repository.getHoldings();
      state = AsyncValue.data(holdings);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Simple holdings list accessor
final holdingsListProvider = Provider<List<HoldingModel>>((ref) {
  final asyncState = ref.watch(holdingsListNotifierProvider);
  return asyncState.value ?? [];
});

/// Holdings Sort Option Provider
final holdingsSortOptionProvider =
    StateProvider<HoldingSortOption>((ref) => HoldingSortOption.pnlDescending);

/// Calculated Portfolio Summary Model
class PortfolioSummary {
  final Money totalInvested;
  final Money currentMarketValue;

  const PortfolioSummary({
    required this.totalInvested,
    required this.currentMarketValue,
  });

  Money get totalPnL => currentMarketValue - totalInvested;

  double get totalPnLPercentage {
    if (totalInvested.paise == 0) return 0.0;
    return (totalPnL.paise / totalInvested.paise) * 100.0;
  }
}

/// Live Calculated Portfolio Summary Provider
final portfolioSummaryProvider = Provider<PortfolioSummary>((ref) {
  final holdings = ref.watch(holdingsListProvider);
  final streamState = ref.watch(marketStreamProvider);
  final marketRepo = ref.watch(marketRepositoryProvider);

  final priceMap = streamState.value ?? marketRepo.getCurrentPrices();

  int totalInvestedPaise = 0;
  int currentMarketValuePaise = 0;

  for (final h in holdings) {
    totalInvestedPaise += h.totalInvestedPaise;
    final ltpPaise =
        priceMap[h.symbol]?.ltpInPaise ?? marketRepo.getLatestPrice(h.symbol)?.ltpInPaise ?? 0;
    currentMarketValuePaise += h.quantity * ltpPaise;
  }

  return PortfolioSummary(
    totalInvested: Money.fromPaise(totalInvestedPaise),
    currentMarketValue: Money.fromPaise(currentMarketValuePaise),
  );
});

/// Dynamically Sorted Live Holdings Provider
final sortedHoldingsProvider = Provider<List<HoldingModel>>((ref) {
  final holdings = ref.watch(holdingsListProvider);
  final sortOption = ref.watch(holdingsSortOptionProvider);
  final streamState = ref.watch(marketStreamProvider);
  final marketRepo = ref.watch(marketRepositoryProvider);

  final priceMap = streamState.value ?? marketRepo.getCurrentPrices();

  final list = List<HoldingModel>.from(holdings);

  list.sort((a, b) {
    final ltpA = priceMap[a.symbol]?.ltpInPaise ??
        marketRepo.getLatestPrice(a.symbol)?.ltpInPaise ??
        0;
    final ltpB = priceMap[b.symbol]?.ltpInPaise ??
        marketRepo.getLatestPrice(b.symbol)?.ltpInPaise ??
        0;

    switch (sortOption) {
      case HoldingSortOption.pnlDescending:
        final pnlA = a.calculatePnL(ltpA).paise;
        final pnlB = b.calculatePnL(ltpB).paise;
        return pnlB.compareTo(pnlA);
      case HoldingSortOption.symbolAscending:
        return a.symbol.compareTo(b.symbol);
      case HoldingSortOption.currentValueDescending:
        final valA = a.calculateCurrentValue(ltpA).paise;
        final valB = b.calculateCurrentValue(ltpB).paise;
        return valB.compareTo(valA);
    }
  });

  return list;
});
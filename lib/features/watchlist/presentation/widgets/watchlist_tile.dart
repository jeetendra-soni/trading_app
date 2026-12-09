import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/market/presentation/widgets/price_flash_tile.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlist_providers.dart';

class WatchlistStockTile extends ConsumerWidget {
  final String symbol;
  final int index;

  const WatchlistStockTile({
    super.key,
    required this.symbol,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(marketRepositoryProvider);
    final stock = repo.getStockBySymbol(symbol);
    final ticker = ref.watch(tickerProvider(symbol));

    return Dismissible(
      key: ValueKey('dismiss_$symbol'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.lossRed,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        ref
            .read(watchlistNotifierProvider.notifier)
            .removeStockFromActive(symbol);
      },
      child: PriceFlashTile(
        ticker: ticker,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: ReorderableDragStartListener(
            index: index,
            child: const Icon(
              Icons.drag_indicator_rounded,
              color: AppColors.textMuted,
            ),
          ),
          title: Text(
            symbol,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            stock?.name ?? symbol,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          trailing: PriceCell(ticker: ticker),
          onTap: () {
            context.push('/stock_detail?symbol=$symbol');
          },
        ),
      ),
    );
  }
}
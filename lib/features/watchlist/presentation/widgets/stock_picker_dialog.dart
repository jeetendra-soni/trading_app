import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/theme/app_colors.dart';

import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/watchlist/presentation/providers/watchlist_providers.dart';

class StockPickerDialog extends ConsumerStatefulWidget {
  const StockPickerDialog({super.key});

  @override
  ConsumerState<StockPickerDialog> createState() => _StockPickerDialogState();
}

class _StockPickerDialogState extends ConsumerState<StockPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(marketRepositoryProvider);
    final allStocks = repo.getAllStocks();
    final activeWatchlist =
        ref.watch(watchlistNotifierProvider).activeWatchlist;
    final existingSymbols = activeWatchlist?.symbols ?? [];

    final filteredStocks = allStocks.where((s) {
      return s.symbol.toLowerCase().contains(_query.toLowerCase()) ||
          s.name.toLowerCase().contains(_query.toLowerCase()) ||
          s.sector.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add Stock to Watchlist',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              hintText: 'Search stock name, symbol or sector...',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: filteredStocks.isEmpty
                ? const Center(
                    child: Text(
                      'No matching stocks found',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredStocks.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final stock = filteredStocks[index];
                      final isAdded = existingSymbols.contains(stock.symbol);
                      final ticker = ref.watch(tickerProvider(stock.symbol));

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          stock.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          stock.name,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PriceCell(ticker: ticker),
                            const SizedBox(width: 12),
                            IconButton(
                              icon: Icon(
                                isAdded
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: isAdded
                                    ? AppColors.gainGreen
                                    : AppColors.primary,
                              ),
                              onPressed: () {
                                if (isAdded) {
                                  ref
                                      .read(watchlistNotifierProvider.notifier)
                                      .removeStockFromActive(stock.symbol);
                                } else {
                                  ref
                                      .read(watchlistNotifierProvider.notifier)
                                      .addStockToActive(stock.symbol);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
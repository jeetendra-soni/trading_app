import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/market/domain/models/stock.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/market/presentation/widgets/price_flash_tile.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(marketRepositoryProvider);
    final stocks = repo.getAllStocks();
    final isStressMode = ref.watch(stressModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Market Feed'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Row(
              children: [
                const Text(
                  'Stress (50+ Ticks/s)',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: isStressMode,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {
                    ref.read(stressModeProvider.notifier).toggleStressMode();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: ListView.separated(
          itemCount: stocks.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final stock = stocks[index];
            return StockMarketTile(key: ValueKey(stock.symbol), stock: stock);
          },
        ),
      ),
    );
  }
}

class StockMarketTile extends ConsumerWidget {
  final Stock stock;

  const StockMarketTile({super.key, required this.stock});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticker = ref.watch(tickerProvider(stock.symbol));

    return PriceFlashTile(
      ticker: ticker,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          stock.symbol,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          stock.name,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        trailing: PriceCell(ticker: ticker),
        onTap: () {
          context.push('/stock_detail?symbol=${stock.symbol}');
        },
      ),
    );
  }
}
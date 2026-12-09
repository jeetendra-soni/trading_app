import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';

/// Stock Header with live LTP and detailed interactive OHLCV inspection bar.
class CandleOhlcHeader extends ConsumerWidget {
  final String symbol;
  final Candle? selectedCandle;

  const CandleOhlcHeader({
    super.key,
    required this.symbol,
    this.selectedCandle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(marketRepositoryProvider);
    final stock = repo.getStockBySymbol(symbol);
    final ticker = ref.watch(tickerProvider(symbol));

    final candle = selectedCandle;

    return Column(
      children: [
        // Main Stock Title & Live LTP Banner
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        symbol,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('NSE',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                  Text(
                    stock?.name ?? '',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              PriceCell(ticker: ticker),
            ],
          ),
        ),

        // Selected Candle OHLCV Bar
        if (candle != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildValueItem('O', candle.open.formatRupees()),
                  const SizedBox(width: 12),
                  _buildValueItem('H', candle.high.formatRupees()),
                  const SizedBox(width: 12),
                  _buildValueItem('L', candle.low.formatRupees()),
                  const SizedBox(width: 12),
                  _buildValueItem('C', candle.close.formatRupees()),
                  const SizedBox(width: 12),
                  _buildValueItem(
                      'Vol', Formatters.formatPercentage(candle.volume.toDouble())),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildValueItem(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/features/chart/domain/models/chart_indicator.dart';
import 'package:trading_app/features/chart/domain/models/indicator_value.dart';
import 'package:trading_app/features/market/domain/models/candle.dart';

/// Info Toolbar / Modal Sheet displaying comprehensive details of a selected Candle
class CandleInfoSheet extends StatelessWidget {
  final String symbol;
  final Candle candle;
  final Map<String, List<IndicatorValue>> indicatorValues;
  final List<ChartIndicatorConfig> activeIndicators;
  final int candleIndex;
  final VoidCallback onClose;
  final VoidCallback onTrade;

  const CandleInfoSheet({
    super.key,
    required this.symbol,
    required this.candle,
    required this.indicatorValues,
    required this.activeIndicators,
    required this.candleIndex,
    required this.onClose,
    required this.onTrade,
  });

  @override
  Widget build(BuildContext context) {
    final isBullish = candle.isBullish;
    final themeColor = isBullish ? AppColors.gainGreen : AppColors.lossRed;

    final candleChangePaise = candle.closeInPaise - candle.openInPaise;
    final candleChangeMoney = Money.fromPaise(candleChangePaise);
    final candleChangePercent =
        candle.openInPaise == 0 ? 0.0 : (candleChangePaise / candle.openInPaise) * 100.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: themeColor),
                    ),
                    child: Text(
                      isBullish ? 'BULLISH' : 'BEARISH',
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    symbol,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
                onPressed: onClose,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            Formatters.formatTimestamp(candle.timestamp),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // Primary OHLC Matrix Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildOhlcBox('OPEN', candle.open.formatRupees()),
                    _buildOhlcBox('HIGH', candle.high.formatRupees()),
                    _buildOhlcBox('LOW', candle.low.formatRupees()),
                    _buildOhlcBox('CLOSE', candle.close.formatRupees()),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Candle Change: ',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        Text(
                          '${Formatters.formatChangeMoney(candleChangeMoney)} (${Formatters.formatPercentage(candleChangePercent)})',
                          style: TextStyle(
                            color: themeColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text(
                          'Volume: ',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        Text(
                          '${candle.volume}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Active Technical Indicators at this selected candle
          if (activeIndicators.any((i) => i.isEnabled)) ...[
            const Text(
              'Technical Indicators at this Candle',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: activeIndicators.where((i) => i.isEnabled).map((ind) {
                final series = indicatorValues[ind.id];
                final val = (series != null && candleIndex < series.length)
                    ? series[candleIndex].value
                    : null;

                final displayStr = val != null ? val.toStringAsFixed(2) : 'N/A';

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: ind.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${ind.name}: ',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                      ),
                      Text(
                        displayStr,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Quick Action Launch Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onTrade,
              icon: const Icon(Icons.bolt, size: 18),
              label: Text('Trade $symbol at ${candle.close.formatRupees()}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOhlcBox(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
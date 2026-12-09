import 'package:flutter/material.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/features/market/domain/models/ticker_data.dart';

/// Reusable Widget for rendering LTP, Change, and Percentage Change.
class PriceCell extends StatelessWidget {
  final TickerData? ticker;
  final CrossAxisAlignment crossAxisAlignment;

  const PriceCell({
    super.key,
    required this.ticker,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) {
    if (ticker == null) {
      return const SizedBox(
        height: 36,
        width: 80,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final isPositive = ticker!.isPositive;
    final isNegative = ticker!.isNegative;
    final color = isPositive
        ? AppColors.gainGreen
        : (isNegative ? AppColors.lossRed : AppColors.textSecondary);

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          ticker!.ltp.formatRupees(),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPositive)
              const Icon(Icons.arrow_drop_up, color: AppColors.gainGreen, size: 16)
            else if (isNegative)
              const Icon(Icons.arrow_drop_down, color: AppColors.lossRed, size: 16),
            Text(
              '${Formatters.formatChangeMoney(ticker!.change)} (${Formatters.formatPercentage(ticker!.changePercent)})',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
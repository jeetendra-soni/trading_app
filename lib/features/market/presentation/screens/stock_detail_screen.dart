import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants/app_routes.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/candlestick_chart.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';

class StockDetailScreen extends ConsumerStatefulWidget {
  final String symbol;

  const StockDetailScreen({super.key, required this.symbol});

  @override
  ConsumerState<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends ConsumerState<StockDetailScreen> {
  String _selectedTimeframe = '1D';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final stockRepo = ref.watch(marketRepositoryProvider);
    final stock = stockRepo.getStockBySymbol(widget.symbol);
    final ticker = ref.watch(tickerProvider(widget.symbol));
    final candles =
        ref.watch(stockCandlesProvider('${widget.symbol}:$_selectedTimeframe'));

    final ltpPaise = ticker?.ltpInPaise ?? stock?.initialPriceInPaise ?? 0;

    final dayHigh = stock?.getDayHigh(ltpPaise).formatRupees() ?? '₹0.00';
    final dayLow = stock?.getDayLow(ltpPaise).formatRupees() ?? '₹0.00';
    final fiftyTwoHigh = stock?.get52WeekHigh(ltpPaise).formatRupees() ?? '₹0.00';
    final fiftyTwoLow = stock?.get52WeekLow(ltpPaise).formatRupees() ?? '₹0.00';

    return Scaffold(
      key: ValueKey('stock_detail_screen_${widget.symbol}'),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.symbol, key: ValueKey('detail_symbol_${widget.symbol}')),
            Text(
              stock?.name ?? '',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: ResponsiveCenter(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Price & Change Banner
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stock?.sector ?? 'Equity',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Money.fromPaise(ltpPaise).formatRupees(),
                                style: textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          PriceCell(
                            key: ValueKey('detail_price_cell_${widget.symbol}'),
                            ticker: ticker,
                          ),
                        ],
                      ),
                    ),

                    // Timeframe Selector Chips
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: ['1D', '1W', '1M', '1Y', 'ALL'].map((tf) {
                          final isSelected = _selectedTimeframe == tf;
                          return ChoiceChip(
                            key: ValueKey('timeframe_chip_$tf'),
                            label: Text(tf),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            labelStyle: textTheme.labelMedium?.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedTimeframe = tf);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Horizontally Scrollable Japanese Candlestick Chart Component
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: JapaneseCandlestickChart(
                            key: ValueKey('${widget.symbol}_$_selectedTimeframe'),
                            candles: candles,
                            height: 280,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Key Stock Statistics Grid
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Key Statistics',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildStatItem(context, 'Day High', dayHigh),
                                  _buildStatItem(context, 'Day Low', dayLow),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildStatItem(context, '52W High', fiftyTwoHigh),
                                  _buildStatItem(context, '52W Low', fiftyTwoLow),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar: BUY / SELL Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      key: ValueKey('detail_buy_button_${widget.symbol}'),
                      onPressed: () {
                        context.push(AppRoutes.tradePath(symbol: widget.symbol, type: 'buy'));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gainGreen,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'BUY',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      key: ValueKey('detail_sell_button_${widget.symbol}'),
                      onPressed: () {
                        context.push(AppRoutes.tradePath(symbol: widget.symbol, type: 'sell'));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lossRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'SELL',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
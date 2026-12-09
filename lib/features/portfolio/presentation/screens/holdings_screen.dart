import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_flash_tile.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/portfolio/presentation/providers/holdings_providers.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  Future<void> _refreshHoldings(WidgetRef ref) async {
    await ref.read(holdingsListNotifierProvider.notifier).loadHoldings();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final holdings = ref.watch(sortedHoldingsProvider);
    final currentSort = ref.watch(holdingsSortOptionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Holdings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Holdings',
            onPressed: () => _refreshHoldings(ref),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => _refreshHoldings(ref),
          child: Column(
            children: [
              // Portfolio Summary Card
              PortfolioSummaryCard(summary: summary),

              const Divider(),

              // Header Controls Row (Sorting)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${holdings.length} Holdings',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.sort,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<HoldingSortOption>(
                            value: currentSort,
                            dropdownColor: AppColors.surface,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            onChanged: (option) {
                              if (option != null) {
                                ref
                                    .read(holdingsSortOptionProvider.notifier)
                                    .state = option;
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: HoldingSortOption.pnlDescending,
                                child: Text('Sort by P&L (High -> Low)'),
                              ),
                              DropdownMenuItem(
                                value: HoldingSortOption.currentValueDescending,
                                child: Text('Sort by Value (High -> Low)'),
                              ),
                              DropdownMenuItem(
                                value: HoldingSortOption.symbolAscending,
                                child: Text('Sort by Symbol (A -> Z)'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Holdings List or Empty State
              Expanded(
                child: holdings.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.4,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.pie_chart_outline_rounded,
                                    size: 64,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No Holdings Available',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Buy stocks from market or watchlist to see portfolio P&L',
                                    style: TextStyle(color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    onPressed: () => context.go('/watchlist'),
                                    child: const Text('Go to Watchlist'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: holdings.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final holding = holdings[index];
                          return HoldingTile(
                            key: ValueKey(holding.symbol),
                            holding: holding,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PortfolioSummaryCard extends StatelessWidget {
  final PortfolioSummary summary;

  const PortfolioSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final pnl = summary.totalPnL;
    final pnlPercent = summary.totalPnLPercentage;
    final isPositive = pnl.paise >= 0;
    final pnlColor = isPositive ? AppColors.gainGreen : AppColors.lossRed;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Invested Value',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.totalInvested.formatRupees(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Current Value',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.currentMarketValue.formatRupees(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total P&L',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      Formatters.formatChangeMoney(pnl),
                      style: TextStyle(
                        color: pnlColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: pnlColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        Formatters.formatPercentage(pnlPercent),
                        style: TextStyle(
                          color: pnlColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HoldingTile extends ConsumerWidget {
  final HoldingModel holding;

  const HoldingTile({super.key, required this.holding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockRepo = ref.watch(marketRepositoryProvider);
    final stock = stockRepo.getStockBySymbol(holding.symbol);
    final ticker = ref.watch(tickerProvider(holding.symbol));

    final ltpPaise =
        ticker?.ltpInPaise ?? stock?.initialPriceInPaise ?? holding.averageCost.paise;
    final currentValue = holding.calculateCurrentValue(ltpPaise);
    final pnl = holding.calculatePnL(ltpPaise);
    final pnlPercent = holding.calculatePnLPercentage(ltpPaise);

    final isPositive = pnl.paise >= 0;
    final pnlColor = isPositive ? AppColors.gainGreen : AppColors.lossRed;

    return PriceFlashTile(
      ticker: ticker,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              holding.symbol,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
            ),
            Text(
              currentValue.formatRupees(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${holding.quantity} Qty • Avg ${holding.averageCost.formatRupees()}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'LTP ${Money.fromPaise(ltpPaise).formatRupees()}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'P&L',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${Formatters.formatChangeMoney(pnl)} (${Formatters.formatPercentage(pnlPercent)})',
                    style: TextStyle(
                      color: pnlColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        onTap: () {
          context.push('/trade?symbol=${holding.symbol}');
        },
      ),
    );
  }
}
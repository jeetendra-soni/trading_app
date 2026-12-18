import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/core/widgets/loading_view.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/presentation/providers/trading_providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  Future<void> _refreshOrders(WidgetRef ref) async {
    await ref.read(walletBalanceProvider.notifier).loadWallet();
    ref.read(paginatedOrdersProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletBalanceProvider);
    final paginatedState = ref.watch(paginatedOrdersProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders & Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Orders',
            onPressed: () => _refreshOrders(ref),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => _refreshOrders(ref),
          child: Column(
            children: [
              // Wallet Card Header
              walletAsync.when(
                data: (balance) => WalletCard(balance: balance),
                loading: () => const SizedBox(
                  height: 100,
                  child: LoadingView(message: 'Loading wallet...'),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Error loading wallet: $err'),
                ),
              ),
              const Divider(),

              // Header Controls: Order History Title, Count & Page Size Dropdown
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order History (${paginatedState.totalCount})',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Text('Per page: ', style: textTheme.bodySmall),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            key: const ValueKey('per_page_dropdown'),
                            value: paginatedState.pageSize,
                            dropdownColor: AppColors.surface,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            onChanged: (newSize) {
                              if (newSize != null) {
                                ref
                                    .read(paginatedOrdersProvider.notifier)
                                    .setPageSize(newSize);
                              }
                            },
                            items: const [
                              DropdownMenuItem(value: 5, child: Text('5')),
                              DropdownMenuItem(value: 10, child: Text('10')),
                              DropdownMenuItem(value: 20, child: Text('20')),
                              DropdownMenuItem(value: 50, child: Text('50')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Order List or Empty State or Loading View
              Expanded(
                child: paginatedState.isLoading
                    ? const LoadingView(message: 'Loading orders page...')
                    : paginatedState.orders.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.35,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.receipt_long_outlined,
                                        size: 64,
                                        color: AppColors.textMuted,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No Orders Yet',
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Executed buy and sell orders will appear here',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: paginatedState.orders.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (context, index) {
                              final order = paginatedState.orders[index];
                              return OrderHistoryTile(order: order);
                            },
                          ),
              ),

              // Pagination Controls Footer Bar
              if (paginatedState.totalCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('previous_page_button'),
                        onPressed: paginatedState.hasPreviousPage
                            ? () => ref
                                .read(paginatedOrdersProvider.notifier)
                                .previousPage()
                            : null,
                        icon: const Icon(Icons.chevron_left, size: 18),
                        label: const Text('Previous'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      Text(
                        'Page ${paginatedState.currentPage} of ${paginatedState.totalPages}',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('next_page_button'),
                        onPressed: paginatedState.hasNextPage
                            ? () => ref
                                .read(paginatedOrdersProvider.notifier)
                                .nextPage()
                            : null,
                        icon: const Icon(Icons.chevron_right, size: 18),
                        label: const Text('Next'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class WalletCard extends ConsumerWidget {
  final Money balance;

  const WalletCard({super.key, required this.balance});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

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
                    Text(
                      'Available Funds (Wallet)',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      balance.formatRupees(),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(walletBalanceProvider.notifier)
                        .addFunds(Money.fromRupees(50000));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Added ₹50,000.00 simulated funds to wallet'),
                        backgroundColor: AppColors.gainGreen,
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Funds'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OrderHistoryTile extends StatelessWidget {
  final OrderModel order;

  const OrderHistoryTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBuy = order.type == OrderType.buy;
    final typeColor = isBuy ? AppColors.gainGreen : AppColors.lossRed;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: typeColor, width: 0.8),
            ),
            child: Text(
              isBuy ? 'BUY' : 'SELL',
              style: TextStyle(
                color: typeColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            order.symbol,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            order.totalAmount.formatRupees(),
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${order.quantity} Qty @ ${order.executionPrice.formatRupees()}',
              style: textTheme.bodySmall,
            ),
            Text(
              Formatters.formatTimestamp(order.timestamp),
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
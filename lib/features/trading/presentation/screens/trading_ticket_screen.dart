import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants/app_routes.dart';
import 'package:trading_app/core/errors/app_exception.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/widgets/responsive_center.dart';
import 'package:trading_app/features/market/presentation/providers/market_providers.dart';
import 'package:trading_app/features/market/presentation/widgets/price_cell.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/portfolio/presentation/providers/holdings_providers.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/presentation/providers/trading_providers.dart';

enum ProductType { delivery, intraday }

enum OrderTypeCategory { market, limit }

class TradingTicketScreen extends ConsumerStatefulWidget {
  final String symbol;
  final OrderType initialType;

  const TradingTicketScreen({
    super.key,
    required this.symbol,
    this.initialType = OrderType.buy,
  });

  @override
  ConsumerState<TradingTicketScreen> createState() => _TradingTicketScreenState();
}

class _TradingTicketScreenState extends ConsumerState<TradingTicketScreen> {
  late OrderType _selectedType;
  ProductType _productType = ProductType.delivery;
  OrderTypeCategory _orderCategory = OrderTypeCategory.market;

  final TextEditingController _quantityController =
      TextEditingController(text: '1');
  final TextEditingController _limitPriceController = TextEditingController();

  int _quantity = 1;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _quantityController.addListener(_onQuantityChanged);
  }

  void _onQuantityChanged() {
    final parsed = int.tryParse(_quantityController.text);
    setState(() {
      _quantity = parsed ?? 0;
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _limitPriceController.dispose();
    super.dispose();
  }

  void _adjustQuantity(int delta) {
    final next = (_quantity + delta).clamp(1, 99999);
    _quantityController.text = next.toString();
  }

  void _addQuickQuantity(int amount) {
    _adjustQuantity(amount);
  }

  Future<void> _submitOrder(int currentLtpPaise) async {
    if (_quantity <= 0 || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final executionPrice = _orderCategory == OrderTypeCategory.limit &&
              _limitPriceController.text.isNotEmpty
          ? (double.parse(_limitPriceController.text) * 100).round()
          : currentLtpPaise;

      final order = await ref
          .read(orderExecutionProvider.notifier)
          .executeOrder(
            symbol: widget.symbol,
            type: _selectedType,
            quantity: _quantity,
            executionPriceInPaise: executionPrice,
          );

      if (mounted) {
        _showConfirmationDialog(context, order);
      }
    } catch (e) {
      if (mounted) {
        final message = e is AppException ? e.message : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.lossRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showConfirmationDialog(BuildContext context, OrderModel order) {
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isBuy = order.type == OrderType.buy;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: isBuy ? AppColors.gainGreen : AppColors.primary,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Order Executed Successfully!',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      context,
                      'Action',
                      '${isBuy ? 'BUY' : 'SELL'} ${order.symbol}',
                      color: isBuy ? AppColors.gainGreen : AppColors.lossRed,
                    ),
                    const Divider(height: 20),
                    _buildSummaryRow(context, 'Product', _productType.name.toUpperCase()),
                    const SizedBox(height: 8),
                    _buildSummaryRow(context, 'Quantity', '${order.quantity} shares'),
                    const SizedBox(height: 8),
                    _buildSummaryRow(
                      context,
                      'Execution Price',
                      order.executionPrice.formatRupees(),
                    ),
                    const Divider(height: 20),
                    _buildSummaryRow(
                      context,
                      'Total Amount Paid',
                      order.totalAmount.formatRupees(),
                      isBold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.orders);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('View Orders'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.go(AppRoutes.holdings);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Go to Portfolio'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value,
      {Color? color, bool isBold = false}) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodyMedium),
        Text(
          value,
          style: (isBold ? textTheme.titleMedium : textTheme.bodyMedium)?.copyWith(
            color: color ?? AppColors.textPrimary,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final stockRepo = ref.watch(marketRepositoryProvider);
    final stock = stockRepo.getStockBySymbol(widget.symbol);
    final ticker = ref.watch(tickerProvider(widget.symbol));

    final walletAsync = ref.watch(walletBalanceProvider);
    final holdings = ref.watch(holdingsListProvider);
    final userHolding = holdings.firstWhere(
      (h) => h.symbol == widget.symbol,
      orElse: () => HoldingModel(
        symbol: widget.symbol,
        quantity: 0,
        totalInvestedPaise: 0,
      ),
    );

    final walletBalance = walletAsync.value ?? Money.zero;
    final currentLtpPaise = ticker?.ltpInPaise ?? stock?.initialPriceInPaise ?? 0;

    final projectedOrderValuePaise = _quantity * currentLtpPaise;
    final projectedOrderValue = Money.fromPaise(projectedOrderValuePaise);

    final isBuy = _selectedType == OrderType.buy;
    final themeColor = isBuy ? AppColors.gainGreen : AppColors.lossRed;

    // Validation checks
    String? validationError;
    if (_quantity <= 0) {
      validationError = 'Enter a valid positive quantity';
    } else if (isBuy && walletBalance.paise < projectedOrderValuePaise) {
      validationError =
          'Insufficient balance. Required: ${projectedOrderValue.formatRupees()}, Available: ${walletBalance.formatRupees()}';
    } else if (!isBuy && userHolding.quantity < _quantity) {
      validationError =
          'Insufficient holdings. Requested: $_quantity, Available: ${userHolding.quantity}';
    }

    final isValid = validationError == null && !_isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('NSE', style: textTheme.labelSmall),
            ),
            const SizedBox(width: 8),
            Text(widget.symbol),
          ],
        ),
      ),
      body: ResponsiveCenter(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Stock & Live LTP Card
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.symbol,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            stock?.name ?? '',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                      PriceCell(ticker: ticker),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Buy / Sell Top Segmented Control
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = OrderType.buy),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isBuy ? AppColors.gainGreen : AppColors.surface,
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                          border: Border.all(color: isBuy ? AppColors.gainGreen : AppColors.border),
                        ),
                        child: Text(
                          'BUY',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isBuy ? Colors.black : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = OrderType.sell),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: !isBuy ? AppColors.lossRed : AppColors.surface,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                          border: Border.all(color: !isBuy ? AppColors.lossRed : AppColors.border),
                        ),
                        child: Text(
                          'SELL',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: !isBuy ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Product Type Segmented Selector (Delivery vs Intraday)
              Text('Product Type', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Delivery (CNC)')),
                      selected: _productType == ProductType.delivery,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: _productType == ProductType.delivery ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() => _productType = ProductType.delivery),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Intraday (MIS)')),
                      selected: _productType == ProductType.intraday,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: _productType == ProductType.intraday ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() => _productType = ProductType.intraday),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Order Type Segmented Selector (Market vs Limit)
              Text('Order Type', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Market')),
                      selected: _orderCategory == OrderTypeCategory.market,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: _orderCategory == OrderTypeCategory.market ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() => _orderCategory = OrderTypeCategory.market),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Limit Price')),
                      selected: _orderCategory == OrderTypeCategory.limit,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: textTheme.labelMedium?.copyWith(
                        color: _orderCategory == OrderTypeCategory.limit ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _orderCategory = OrderTypeCategory.limit;
                          _limitPriceController.text =
                              Money.fromPaise(currentLtpPaise).toRupees.toStringAsFixed(2);
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Limit Price Input Field (Shown if Limit selected)
              if (_orderCategory == OrderTypeCategory.limit) ...[
                Text('Limit Price (₹)', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                TextField(
                  controller: _limitPriceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(hintText: 'Enter Limit Price'),
                ),
                const SizedBox(height: 20),
              ],

              // Quantity Controls with Quick Chips (+1, +5, +10, +50, MAX)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Quantity', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  Text(
                    isBuy
                        ? 'Wallet: ${walletBalance.formatRupees()}'
                        : 'Available Qty: ${userHolding.quantity}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => _adjustQuantity(-1),
                    icon: const Icon(Icons.remove),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: () => _adjustQuantity(1),
                    icon: const Icon(Icons.add),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Quick Add Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ActionChip(label: const Text('+1'), onPressed: () => _addQuickQuantity(1)),
                  ActionChip(label: const Text('+5'), onPressed: () => _addQuickQuantity(5)),
                  ActionChip(label: const Text('+10'), onPressed: () => _addQuickQuantity(10)),
                  ActionChip(label: const Text('+50'), onPressed: () => _addQuickQuantity(50)),
                  ActionChip(
                    label: const Text('MAX'),
                    onPressed: () {
                      if (isBuy && currentLtpPaise > 0) {
                        final maxQty = walletBalance.paise ~/ currentLtpPaise;
                        _quantityController.text = max(1, maxQty).toString();
                      } else if (!isBuy) {
                        _quantityController.text = max(1, userHolding.quantity).toString();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Order Financial Breakdown Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Execution Price', style: textTheme.bodyMedium),
                          Text(
                            Money.fromPaise(currentLtpPaise).formatRupees(),
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Required Funds / Order Value',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            projectedOrderValue.formatRupees(),
                            style: textTheme.titleLarge?.copyWith(
                              color: themeColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Inline Validation Message
              if (validationError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.lossRed, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          validationError,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.lossRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Swipe-to-Execute Action Slider Component
              _SwipeToExecuteSlider(
                isBuy: isBuy,
                isValid: isValid,
                isSubmitting: _isSubmitting,
                symbol: widget.symbol,
                onExecute: () => _submitOrder(currentLtpPaise),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Standard Fintech Swipe-To-Execute Action Slider Widget
class _SwipeToExecuteSlider extends StatefulWidget {
  final bool isBuy;
  final bool isValid;
  final bool isSubmitting;
  final String symbol;
  final VoidCallback onExecute;

  const _SwipeToExecuteSlider({
    required this.isBuy,
    required this.isValid,
    required this.isSubmitting,
    required this.symbol,
    required this.onExecute,
  });

  @override
  State<_SwipeToExecuteSlider> createState() => _SwipeToExecuteSliderState();
}

class _SwipeToExecuteSliderState extends State<_SwipeToExecuteSlider> {
  double _dragPosition = 0.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final themeColor = widget.isBuy ? AppColors.gainGreen : AppColors.lossRed;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - 56.0;

        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: widget.isValid ? themeColor.withValues(alpha: 0.2) : AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: widget.isValid ? themeColor : AppColors.border),
          ),
          child: Stack(
            children: [
              Center(
                child: widget.isSubmitting
                    ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                    : Text(
                        'SWIPE TO ${widget.isBuy ? 'BUY' : 'SELL'} ${widget.symbol} ▶▶',
                        style: textTheme.titleMedium?.copyWith(
                          color: widget.isValid ? AppColors.textPrimary : AppColors.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              Positioned(
                left: _dragPosition,
                top: 3,
                bottom: 3,
                child: GestureDetector(
                  onHorizontalDragUpdate: widget.isValid && !widget.isSubmitting
                      ? (details) {
                          setState(() {
                            _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
                          });
                        }
                      : null,
                  onHorizontalDragEnd: widget.isValid && !widget.isSubmitting
                      ? (details) {
                          if (_dragPosition >= maxDrag * 0.75) {
                            setState(() => _dragPosition = maxDrag);
                            widget.onExecute();
                          } else {
                            setState(() => _dragPosition = 0.0);
                          }
                        }
                      : null,
                  child: Container(
                    width: 50,
                    decoration: BoxDecoration(
                      color: widget.isValid ? themeColor : AppColors.border,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                    child: Icon(
                      widget.isBuy ? Icons.arrow_forward_rounded : Icons.arrow_forward_rounded,
                      color: widget.isBuy ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/errors/app_exception.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/portfolio/data/holdings_repository_impl.dart';
import 'package:trading_app/features/portfolio/domain/models/holding_model.dart';
import 'package:trading_app/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:trading_app/features/portfolio/presentation/providers/holdings_providers.dart';
import 'package:trading_app/features/trading/data/trading_repository_impl.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/domain/repositories/trading_repository.dart';

final tradingRepositoryProvider = Provider<TradingRepository>((ref) {
  return TradingRepositoryImpl();
});

final holdingsRepositoryProvider = Provider<HoldingsRepository>((ref) {
  return HoldingsRepositoryImpl();
});

/// Wallet Balance Provider
final walletBalanceProvider =
    StateNotifierProvider<WalletNotifier, AsyncValue<Money>>((ref) {
  final tradingRepo = ref.watch(tradingRepositoryProvider);
  return WalletNotifier(tradingRepo);
});

class WalletNotifier extends StateNotifier<AsyncValue<Money>> {
  final TradingRepository _repository;

  WalletNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadWallet();
  }

  Future<void> loadWallet() async {
    try {
      final balance = await _repository.getWalletBalance();
      state = AsyncValue.data(balance);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addFunds(Money amount) async {
    final current = state.value ?? Money.zero;
    final updated = current + amount;
    await _repository.updateWalletBalance(updated);
    state = AsyncValue.data(updated);
  }
}

/// Order History Provider
final orderHistoryProvider =
    StateNotifierProvider<OrderHistoryNotifier, AsyncValue<List<OrderModel>>>(
        (ref) {
  final tradingRepo = ref.watch(tradingRepositoryProvider);
  return OrderHistoryNotifier(tradingRepo);
});

class OrderHistoryNotifier
    extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final TradingRepository _repository;

  OrderHistoryNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final orders = await _repository.getOrderHistory();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void addOrderLocally(OrderModel order) {
    final current = state.value ?? [];
    state = AsyncValue.data([order, ...current]);
  }
}

/// Order Execution Service Notifier
final orderExecutionProvider =
    StateNotifierProvider<OrderExecutionNotifier, AsyncValue<OrderModel?>>(
        (ref) {
  final tradingRepo = ref.watch(tradingRepositoryProvider);
  final holdingsRepo = ref.watch(holdingsRepositoryProvider);
  return OrderExecutionNotifier(tradingRepo, holdingsRepo, ref);
});

class OrderExecutionNotifier
    extends StateNotifier<AsyncValue<OrderModel?>> {
  final TradingRepository _tradingRepo;
  final HoldingsRepository _holdingsRepo;
  final Ref _ref;

  OrderExecutionNotifier(this._tradingRepo, this._holdingsRepo, this._ref)
      : super(const AsyncValue.data(null));

  Future<OrderModel> executeOrder({
    required String symbol,
    required OrderType type,
    required int quantity,
    required int executionPriceInPaise,
  }) async {
    state = const AsyncValue.loading();

    try {
      if (quantity <= 0) {
        throw const ValidationException('Quantity must be a positive integer');
      }
      if (executionPriceInPaise <= 0) {
        throw const ValidationException('Invalid market LTP for order');
      }

      final walletBalance = await _tradingRepo.getWalletBalance();
      final totalAmountPaise = quantity * executionPriceInPaise;
      final totalAmountMoney = Money.fromPaise(totalAmountPaise);

      final existingHolding = await _holdingsRepo.getHoldingBySymbol(symbol);

      if (type == OrderType.buy) {
        if (walletBalance.paise < totalAmountPaise) {
          throw InsufficientBalanceException(
            'Insufficient balance. Required: ${totalAmountMoney.formatRupees()}, Available: ${walletBalance.formatRupees()}',
          );
        }

        // Deduct Wallet Balance
        final newBalance = walletBalance - totalAmountMoney;
        await _tradingRepo.updateWalletBalance(newBalance);

        // Update Holdings
        if (existingHolding != null) {
          final updatedHolding = existingHolding.copyWith(
            quantity: existingHolding.quantity + quantity,
            totalInvestedPaise:
                existingHolding.totalInvestedPaise + totalAmountPaise,
          );
          await _holdingsRepo.saveHolding(updatedHolding);
        } else {
          final newHolding = HoldingModel(
            symbol: symbol,
            quantity: quantity,
            totalInvestedPaise: totalAmountPaise,
          );
          await _holdingsRepo.saveHolding(newHolding);
        }
      } else {
        // SELL Order
        final currentQty = existingHolding?.quantity ?? 0;
        if (currentQty < quantity) {
          throw InsufficientHoldingException(
            'Insufficient holding quantity. Requested: $quantity, Available: $currentQty',
          );
        }

        // Add proceeds to Wallet
        final newBalance = walletBalance + totalAmountMoney;
        await _tradingRepo.updateWalletBalance(newBalance);

        // Update Holdings
        final remainingQty = currentQty - quantity;
        if (remainingQty <= 0) {
          await _holdingsRepo.deleteHolding(symbol);
        } else {
          final avgCostPaise =
              existingHolding!.totalInvestedPaise / existingHolding.quantity;
          final soldInvestedCost = (avgCostPaise * quantity).round();
          final remainingInvested =
              existingHolding.totalInvestedPaise - soldInvestedCost;

          final updatedHolding = existingHolding.copyWith(
            quantity: remainingQty,
            totalInvestedPaise: remainingInvested,
          );
          await _holdingsRepo.saveHolding(updatedHolding);
        }
      }

      // Record Order
      final order = OrderModel(
        id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
        symbol: symbol,
        type: type,
        quantity: quantity,
        executionPriceInPaise: executionPriceInPaise,
        totalAmountInPaise: totalAmountPaise,
        timestamp: DateTime.now(),
        status: OrderStatus.executed,
      );

      await _tradingRepo.saveOrder(order);

      // Refresh Providers
      _ref.read(walletBalanceProvider.notifier).loadWallet();
      _ref.read(orderHistoryProvider.notifier).addOrderLocally(order);
      _ref.read(holdingsListNotifierProvider.notifier).loadHoldings();

      state = AsyncValue.data(order);
      return order;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trading_app/core/constants/app_routes.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/features/chart/presentation/screens/stock_chart_screen.dart';
import 'package:trading_app/features/market/presentation/screens/market_screen.dart';
import 'package:trading_app/features/portfolio/presentation/screens/holdings_screen.dart';
import 'package:trading_app/features/trading/domain/models/order_model.dart';
import 'package:trading_app/features/trading/presentation/screens/orders_screen.dart';
import 'package:trading_app/features/trading/presentation/screens/trading_ticket_screen.dart';
import 'package:trading_app/features/watchlist/presentation/screens/watchlist_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.watchlist,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShellScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.market,
            builder: (context, state) => const MarketScreen(),
          ),
          GoRoute(
            path: AppRoutes.watchlist,
            builder: (context, state) => const WatchlistScreen(),
          ),
          GoRoute(
            path: AppRoutes.holdings,
            builder: (context, state) => const HoldingsScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const OrdersScreen(),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.stockDetail,
        builder: (context, state) {
          final symbol = state.uri.queryParameters['symbol'] ?? 'RELIANCE';
          return StockChartScreen(initialSymbol: symbol);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.trade,
        builder: (context, state) {
          final symbol = state.uri.queryParameters['symbol'] ?? 'RELIANCE';
          final typeStr = state.uri.queryParameters['type'] ?? 'buy';
          final initialType = typeStr.toLowerCase() == 'sell'
              ? OrderType.sell
              : OrderType.buy;
          return TradingTicketScreen(
            symbol: symbol,
            initialType: initialType,
          );
        },
      ),
    ],
  );
}

class MainShellScaffold extends StatelessWidget {
  final Widget child;

  const MainShellScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppRoutes.market)) return 0;
    if (location.startsWith(AppRoutes.watchlist)) return 1;
    if (location.startsWith(AppRoutes.holdings)) return 2;
    if (location.startsWith(AppRoutes.orders)) return 3;
    return 1;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go(AppRoutes.market);
        break;
      case 1:
        context.go(AppRoutes.watchlist);
        break;
      case 2:
        context.go(AppRoutes.holdings);
        break;
      case 3:
        context.go(AppRoutes.orders);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_rounded),
            label: 'Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outline_rounded),
            activeIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline_rounded),
            activeIcon: Icon(Icons.pie_chart_rounded),
            label: 'Holdings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
/// Global application configuration constants.
class AppConstants {
  AppConstants._();

  static const String appName = '021 Trading App';
  
  /// Default wallet balance: ₹ 10,00,000 (10 Lakhs INR in Paise = 100000000 paise)
  static const int initialWalletBalancePaise = 100000000;

  /// Default market tick rate interval in milliseconds (e.g. 500ms = 2 ticks/sec)
  static const int defaultTickIntervalMs = 500;

  /// Stress mode market tick rate interval in milliseconds (e.g. 20ms = 50 ticks/sec)
  static const int stressTickIntervalMs = 20;

  /// Maximum random price fluctuation percentage per tick (+/- 0.5%)
  static const double maxPriceTickChangePercent = 0.5;

  /// Hive Box Names
  static const String watchlistBoxName = 'watchlists_box';
  static const String walletBoxName = 'wallet_box';
  static const String holdingsBoxName = 'holdings_box';
  static const String ordersBoxName = 'orders_box';
}
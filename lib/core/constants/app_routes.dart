/// App route name constants and path builders.
abstract class AppRoutes {
  AppRoutes._();

  static const String market = '/market';
  static const String watchlist = '/watchlist';
  static const String holdings = '/holdings';
  static const String orders = '/orders';
  static const String stockDetail = '/stock_detail';
  static const String trade = '/trade';

  /// Formats stock detail route path with query parameters.
  static String stockDetailPath(String symbol) =>
      '$stockDetail?symbol=$symbol';

  /// Formats trading ticket route path with query parameters.
  static String tradePath({required String symbol, String type = 'buy'}) =>
      '$trade?symbol=$symbol&type=$type';
}
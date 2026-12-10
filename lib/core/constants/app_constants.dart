
class AppConstants {
  AppConstants._();

  // App
  static const String appName = 'TradePulse';

  // Database configuration
  static const String dbName = 'trade_pulse.db';
  static const int dbVersion = 1;

  // Table names
  static const String watchlistTable = 'watchlists';
  static const String watchlistStocksTable = 'watchlist_stocks';
  static const String holdingsTable = 'holdings';
  static const String walletTable = 'wallet';
  static const String ordersTable = 'orders';

  // Initial wallet balance: ₹10,00,000
  static const int initialWalletBalancePaise = 100000000;

  // Market feed configuration
  static const int normalTickIntervalMs = 100;
  static const int stressTickIntervalMs = 20;
}

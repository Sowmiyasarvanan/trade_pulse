
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart';

// Core
import '../../features/trading/data/ datasources/trading_local_data_source.dart';
import '../../features/trading/data/ repositories/trading_repository_impl.dart';
import '../../features/watchlist/data/ repositories/watchlist_repository_impl.dart';
import '../database/app_database.dart';

// Market
import '../../features/market/data/datasources/mock_market_data_source.dart';
import '../../features/market/data/repositories/market_repository_impl.dart';
import '../../features/market/domain/repositories/market_repository.dart';
import '../../features/market/presentation/bloc/market_bloc.dart';

// Watchlist
import '../../features/watchlist/data/datasources/watchlist_local_data_source.dart';
import '../../features/watchlist/domain/repositories/watchlist_repository.dart';
import '../../features/watchlist/presentation/bloc/watchlist_bloc.dart';

// Trading
import '../../features/trading/domain/repositories/trading_repository.dart';
import '../../features/trading/presentation/bloc/trading_bloc.dart';

// Holdings
import '../../features/holdings/data/datasources/holdings_local_datasource.dart';
import '../../features/holdings/data/repositories/holdings_repository_impl.dart';
import '../../features/holdings/domain/repositories/holdings_repository.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Prevent duplicate registrations
  if (sl.isRegistered<AppDatabase>()) {
    return;
  }

  // ------------------------------------
  // DATABASE
  // ------------------------------------

  sl.registerLazySingleton<AppDatabase>(
        () => AppDatabase.instance,
  );

  // Initialize the single shared database
  final Database database = await sl<AppDatabase>().database;

  // ------------------------------------
  // MARKET MODULE
  // ------------------------------------

  sl.registerLazySingleton<MockMarketDataSource>(
        () => MockMarketDataSource(),
  );

  sl.registerLazySingleton<MarketRepository>(
        () => MarketRepositoryImpl(
      sl<MockMarketDataSource>(),
    ),
  );

  sl.registerFactory<MarketBloc>(
        () => MarketBloc(
      sl<MarketRepository>(),
    ),
  );

  // ------------------------------------
  // WATCHLIST MODULE
  // ------------------------------------

  sl.registerLazySingleton<WatchlistLocalDataSource>(
        () => WatchlistLocalDataSource(database),
  );

  sl.registerLazySingleton<WatchlistRepository>(
        () => WatchlistRepositoryImpl(
      sl<WatchlistLocalDataSource>(),
    ),
  );

  sl.registerFactory<WatchlistBloc>(
        () => WatchlistBloc(
      sl<WatchlistRepository>(),
    ),
  );

  // ------------------------------------
  // TRADING MODULE
  // ------------------------------------

  sl.registerLazySingleton<TradingLocalDataSource>(
        () => TradingLocalDataSource(database),
  );

  sl.registerLazySingleton<TradingRepository>(
        () => TradingRepositoryImpl(
      sl<TradingLocalDataSource>(),
    ),
  );

  sl.registerFactory<TradingBloc>(
        () => TradingBloc(
      sl<TradingRepository>(),
    ),
  );

  // ------------------------------------
  // HOLDINGS MODULE
  // ------------------------------------

  sl.registerLazySingleton<HoldingsLocalDataSource>(
        () => HoldingsLocalDataSource(
      appDatabase: sl<AppDatabase>(),
    ),
  );

  sl.registerLazySingleton<HoldingsRepository>(
        () => HoldingsRepositoryImpl(
      localDataSource: sl<HoldingsLocalDataSource>(),
    ),
  );

  // ------------------------------------
  // DEPENDENCIES INITIALIZED
  // ------------------------------------

  print('================================');
  print('TradePulse dependencies initialized');
  print('MarketBloc registered');
  print('WatchlistBloc registered');
  print('TradingBloc registered');
  print('HoldingsRepository registered');
  print('Shared SQLite database initialized');
  print('================================');
}

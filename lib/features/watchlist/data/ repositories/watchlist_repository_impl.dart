
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/watchlist_local_data_source.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource dataSource;

  WatchlistRepositoryImpl(this.dataSource);

  @override
  Future<List<StockWatchlist>> getWatchlists() {
    return dataSource.getWatchlists();
  }

  @override
  Future<void> createWatchlist(String name) {
    return dataSource.createWatchlist(name);
  }

  @override
  Future<void> renameWatchlist(int id, String name) {
    return dataSource.renameWatchlist(id, name);
  }

  @override
  Future<void> deleteWatchlist(int id) {
    return dataSource.deleteWatchlist(id);
  }

  @override
  Future<void> addStock(int watchlistId, String symbol) {
    return dataSource.addStock(watchlistId, symbol);
  }

  @override
  Future<void> removeStock(int watchlistId, String symbol) {
    return dataSource.removeStock(watchlistId, symbol);
  }

  @override
  Future<void> reorderStocks(
      int watchlistId,
      List<String> symbols,
      ) {
    return dataSource.reorderStocks(watchlistId, symbols);
  }
}

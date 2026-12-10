
import '../entities/watchlist.dart';

abstract class WatchlistRepository {
  Future<List<StockWatchlist>> getWatchlists();

  Future<void> createWatchlist(String name);

  Future<void> renameWatchlist(int id, String name);

  Future<void> deleteWatchlist(int id);

  Future<void> addStock(int watchlistId, String symbol);

  Future<void> removeStock(int watchlistId, String symbol);

  Future<void> reorderStocks(
      int watchlistId,
      List<String> symbols,
      );
}

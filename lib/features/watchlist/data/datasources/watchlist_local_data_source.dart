
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/watchlist.dart';



class WatchlistLocalDataSource {
  final Database database;

  WatchlistLocalDataSource(this.database);

  Future<List<StockWatchlist>> getWatchlists() async {
    final lists = await database.query(
      'watchlists',
      orderBy: 'id ASC',
    );

    final result = <StockWatchlist>[];

    for (final item in lists) {
      final id = item['id'] as int;

      final stocks = await database.query(
        'watchlist_stocks',
        where: 'watchlist_id = ?',
        whereArgs: [id],
        orderBy: 'position ASC',
      );

      result.add(
        StockWatchlist(
          id: id,
          name: item['name'] as String,
          symbols: stocks
              .map((e) => e['symbol'] as String)
              .toList(),
        ),
      );
    }

    return result;
  }

  Future<void> createWatchlist(String name) async {
    await database.insert(
      'watchlists',
      {'name': name},
    );
  }

  Future<void> renameWatchlist(int id, String name) async {
    await database.update(
      'watchlists',
      {'name': name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteWatchlist(int id) async {
    await database.transaction((txn) async {
      await txn.delete(
        'watchlist_stocks',
        where: 'watchlist_id = ?',
        whereArgs: [id],
      );

      await txn.delete(
        'watchlists',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> addStock(int id, String symbol) async {
    final count = Sqflite.firstIntValue(
      await database.rawQuery(
        'SELECT COUNT(*) FROM watchlist_stocks '
            'WHERE watchlist_id = ?',
        [id],
      ),
    ) ?? 0;

    await database.insert(
      'watchlist_stocks',
      {
        'watchlist_id': id,
        'symbol': symbol,
        'position': count,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeStock(int id, String symbol) async {
    await database.delete(
      'watchlist_stocks',
      where: 'watchlist_id = ? AND symbol = ?',
      whereArgs: [id, symbol],
    );

    final stocks = await database.query(
      'watchlist_stocks',
      where: 'watchlist_id = ?',
      whereArgs: [id],
      orderBy: 'position ASC',
    );

    await reorderStocks(
      id,
      stocks.map((e) => e['symbol'] as String).toList(),
    );
  }

  Future<void> reorderStocks(
      int id,
      List<String> symbols,
      ) async {
    await database.transaction((txn) async {
      for (var i = 0; i < symbols.length; i++) {
        await txn.update(
          'watchlist_stocks',
          {'position': i},
          where: 'watchlist_id = ? AND symbol = ?',
          whereArgs: [id, symbols[i]],
        );
      }
    });
  }
}

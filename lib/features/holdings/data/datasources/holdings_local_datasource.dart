
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/portfolio_holding.dart';

class HoldingsLocalDataSource {
  final AppDatabase appDatabase;

  HoldingsLocalDataSource({
    required this.appDatabase,
  });

  Future<List<Holding>> getHoldings() async {
    final Database db = await appDatabase.database;

    final List<Map<String, dynamic>> result =
    await db.query(
      'holdings',
      columns: [
        'symbol',
        'quantity',
        'avg_buy_price_paise',
      ],
      orderBy: 'symbol ASC',
    );

    return result.map((row) {
      return Holding(
        symbol: row['symbol'] as String,
        quantity: row['quantity'] as int,
        avgBuyPricePaise:
        row['avg_buy_price_paise'] as int,
      );
    }).toList();
  }
}

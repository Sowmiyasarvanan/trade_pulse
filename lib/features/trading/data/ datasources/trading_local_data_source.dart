import 'package:sqflite/sqflite.dart';

import '../../domain/entities/holding.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/entities/wallet.dart';

class TradingLocalDataSource {
  final Database database;

  TradingLocalDataSource(this.database);

  static const String walletTable = 'wallet';
  static const String holdingsTable = 'holdings';
  static const String ordersTable = 'orders';

  Future<Wallet> getWallet() async {
    final result = await database.query(
      walletTable,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Wallet not found');
    }

    return Wallet(
      balancePaise: result.first['balance_paise'] as int,
    );
  }

  Future<List<Holding>> getHoldings() async {
    final result = await database.query(
      holdingsTable,
      where: 'quantity > 0',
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

  Future<List<TradeOrder>> getOrders() async {
    final result = await database.query(
      ordersTable,
      orderBy: 'id DESC',
    );

    return result.map(_mapOrder).toList();
  }

  TradeOrder _mapOrder(Map<String, Object?> row) {
    return TradeOrder(
      id: row['id'] as int?,
      symbol: row['symbol'] as String,
      side: row['side'] == 'buy'
          ? OrderSide.buy
          : OrderSide.sell,
      quantity: row['quantity'] as int,
      executionPricePaise:
      row['execution_price_paise'] as int,
      orderValuePaise:
      row['order_value_paise'] as int,
      createdAt: row['created_at'] as String,
    );
  }

  Future<TradeOrder> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int executionPricePaise,
  }) async {
    if (quantity <= 0) {
      throw Exception('Please enter a valid quantity');
    }

    if (executionPricePaise <= 0) {
      throw Exception('Invalid execution price');
    }

    final orderValue = quantity * executionPricePaise;

    return database.transaction((txn) async {
      final walletResult = await txn.query(
        walletTable,
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (walletResult.isEmpty) {
        throw Exception('Wallet not found');
      }

      final walletBalance =
      walletResult.first['balance_paise'] as int;

      final holdingResult = await txn.query(
        holdingsTable,
        where: 'symbol = ?',
        whereArgs: [symbol],
        limit: 1,
      );

      if (side == OrderSide.buy) {
        if (walletBalance < orderValue) {
          throw Exception('Insufficient wallet balance');
        }

        await txn.update(
          walletTable,
          {'balance_paise': walletBalance - orderValue},
          where: 'id = ?',
          whereArgs: [1],
        );

        if (holdingResult.isEmpty) {
          await txn.insert(holdingsTable, {
            'symbol': symbol,
            'quantity': quantity,
            'avg_buy_price_paise': executionPricePaise,
          });
        } else {
          final oldQuantity =
          holdingResult.first['quantity'] as int;

          final oldAverage =
          holdingResult.first['avg_buy_price_paise'] as int;

          final newQuantity = oldQuantity + quantity;

          // Weighted average cost, rounded to nearest paise.
          final newAverage =
              ((oldQuantity * oldAverage) + orderValue +
                  newQuantity ~/ 2) ~/
                  newQuantity;

          await txn.update(
            holdingsTable,
            {
              'quantity': newQuantity,
              'avg_buy_price_paise': newAverage,
            },
            where: 'symbol = ?',
            whereArgs: [symbol],
          );
        }
      } else {
        if (holdingResult.isEmpty) {
          throw Exception('You do not own this stock');
        }

        final availableQuantity =
        holdingResult.first['quantity'] as int;

        if (quantity > availableQuantity) {
          throw Exception(
            'Insufficient holdings. Available quantity: $availableQuantity',
          );
        }

        await txn.update(
          walletTable,
          {'balance_paise': walletBalance + orderValue},
          where: 'id = ?',
          whereArgs: [1],
        );

        final remainingQuantity =
            availableQuantity - quantity;

        if (remainingQuantity == 0) {
          await txn.delete(
            holdingsTable,
            where: 'symbol = ?',
            whereArgs: [symbol],
          );
        } else {
          await txn.update(
            holdingsTable,
            {'quantity': remainingQuantity},
            where: 'symbol = ?',
            whereArgs: [symbol],
          );
        }
      }

      final createdAt = DateTime.now().toIso8601String();

      final orderId = await txn.insert(ordersTable, {
        'symbol': symbol,
        'side': side == OrderSide.buy ? 'buy' : 'sell',
        'quantity': quantity,
        'execution_price_paise': executionPricePaise,
        'order_value_paise': orderValue,
        'created_at': createdAt,
      });

      return TradeOrder(
        id: orderId,
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPricePaise: executionPricePaise,
        orderValuePaise: orderValue,
        createdAt: createdAt,
      );
    });
  }
}
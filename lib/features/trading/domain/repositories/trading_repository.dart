import '../entities/wallet.dart';
import '../entities/holding.dart';
import '../entities/trade_order.dart';

abstract class TradingRepository {
  Future<Wallet> getWallet();

  Future<List<Holding>> getHoldings();

  Future<List<TradeOrder>> getOrders();

  Future<TradeOrder> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int executionPricePaise,
  });
}
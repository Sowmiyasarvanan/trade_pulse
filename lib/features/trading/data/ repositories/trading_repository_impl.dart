import '../ datasources/trading_local_data_source.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/trading_repository.dart';


class TradingRepositoryImpl implements TradingRepository {
  final TradingLocalDataSource dataSource;

  TradingRepositoryImpl(this.dataSource);

  @override
  Future<Wallet> getWallet() {
    return dataSource.getWallet();
  }

  @override
  Future<List<Holding>> getHoldings() {
    return dataSource.getHoldings();
  }

  @override
  Future<List<TradeOrder>> getOrders() {
    return dataSource.getOrders();
  }

  @override
  Future<TradeOrder> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int executionPricePaise,
  }) {
    return dataSource.executeOrder(
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPricePaise: executionPricePaise,
    );
  }
}
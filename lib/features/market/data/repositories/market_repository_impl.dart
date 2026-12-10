
import '../../domain/entities/stock_price.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/mock_market_data_source.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MockMarketDataSource dataSource;

  MarketRepositoryImpl(this.dataSource);

  @override
  Map<String, StockPrice> get currentPrices =>
      dataSource.currentPrices;

  @override
  Stream<StockPrice> get priceStream =>
      dataSource.priceStream;

  @override
  Future<void> initialize() async {
    await dataSource.initialize();
  }

  @override
  void start() {
    dataSource.start();
  }

  @override
  void stop() {
    dataSource.stop();
  }

  @override
  Future<void> dispose() {
    return dataSource.dispose();
  }
}

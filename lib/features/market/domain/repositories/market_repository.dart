
import '../entities/stock_price.dart';

abstract class MarketRepository {
  Map<String, StockPrice> get currentPrices;

  Stream<StockPrice> get priceStream;

  Future<void> initialize();

  void start();

  void stop();

  Future<void> dispose();
}

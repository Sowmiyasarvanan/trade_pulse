
import '../entities/portfolio_holding.dart';

abstract class HoldingsRepository {
  Future<List<Holding>> getHoldings();
}

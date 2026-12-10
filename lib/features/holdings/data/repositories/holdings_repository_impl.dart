
import '../../domain/entities/portfolio_holding.dart';
import '../../domain/repositories/holdings_repository.dart';
import '../datasources/holdings_local_datasource.dart';

class HoldingsRepositoryImpl implements HoldingsRepository {
  final HoldingsLocalDataSource localDataSource;

  HoldingsRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<List<Holding>> getHoldings() async {
    try {
      return await localDataSource.getHoldings();
    } catch (e) {
      throw Exception('Failed to fetch holdings: $e');
    }
  }
}


import 'dart:async';
import 'dart:math';

import '../../../../core/constants/stock_constants.dart';
import '../../domain/entities/stock_price.dart';

class MockMarketDataSource {
  MockMarketDataSource({
    this.tickInterval = const Duration(milliseconds: 100),
  });

  final Duration tickInterval;

  final StreamController<StockPrice> _controller =
  StreamController<StockPrice>.broadcast();

  final Map<String, StockPrice> _prices = {};

  final Random _random = Random();

  Timer? _timer;

  int _currentIndex = 0;

  Stream<StockPrice> get priceStream => _controller.stream;

  Map<String, StockPrice> get currentPrices =>
      Map.unmodifiable(_prices);

  Future<void> initialize() async {
    if (_prices.isNotEmpty) return;

    for (final stock in StockConstants.stocks) {
      final symbol = stock['symbol'] as String;
      final name = stock['name'] as String;
      final price = stock['pricePaise'] as int;

      _prices[symbol] = StockPrice(
        symbol: symbol,
        name: name,
        ltpPaise: price,
        previousClosePaise: price,
      );
    }
  }

  void start() {
    if (_timer != null) return;

    _timer = Timer.periodic(tickInterval, (_) {
      _emitNextTick();
    });
  }

  void _emitNextTick() {
    if (_prices.isEmpty || _controller.isClosed) return;

    final symbols = _prices.keys.toList();

    final symbol = symbols[_currentIndex % symbols.length];

    _currentIndex++;

    final current = _prices[symbol]!;

    // Random price movement from -100 to +100 paise.
    final movement = _random.nextInt(201) - 100;

    final updated = current.copyWith(
      ltpPaise: max(
        1,
        current.ltpPaise + movement,
      ),
    );

    _prices[symbol] = updated;

    _controller.add(updated);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();

    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

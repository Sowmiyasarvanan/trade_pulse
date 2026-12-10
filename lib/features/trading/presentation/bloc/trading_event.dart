import 'package:equatable/equatable.dart';

import '../../domain/entities/trade_order.dart';

abstract class TradingEvent extends Equatable {
  const TradingEvent();

  @override
  List<Object?> get props => [];
}

class TradingLoaded extends TradingEvent {
  const TradingLoaded();
}

class TradingOrderSubmitted extends TradingEvent {
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;

  const TradingOrderSubmitted({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
  });

  @override
  List<Object?> get props => [
    symbol,
    side,
    quantity,
    executionPricePaise,
  ];
}
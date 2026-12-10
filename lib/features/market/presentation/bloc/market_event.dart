
import 'package:equatable/equatable.dart';

import '../../domain/entities/stock_price.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

class MarketStarted extends MarketEvent {}

class MarketTickReceived extends MarketEvent {
  final StockPrice stock;

  const MarketTickReceived(this.stock);

  @override
  List<Object?> get props => [stock];
}

class MarketStopped extends MarketEvent {}

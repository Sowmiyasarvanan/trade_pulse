
import 'package:equatable/equatable.dart';

import '../../domain/entities/stock_price.dart';

abstract class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object?> get props => [];
}

class MarketInitial extends MarketState {}

class MarketLoading extends MarketState {}

class MarketLoaded extends MarketState {
  final Map<String, StockPrice> stocks;

  const MarketLoaded(this.stocks);

  @override
  List<Object?> get props => [stocks];
}

class MarketError extends MarketState {
  final String message;

  const MarketError(this.message);

  @override
  List<Object?> get props => [message];
}

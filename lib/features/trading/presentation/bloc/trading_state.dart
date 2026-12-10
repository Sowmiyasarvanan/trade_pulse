import 'package:equatable/equatable.dart';

import '../../domain/entities/wallet.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/trade_order.dart';

abstract class TradingState extends Equatable {
  const TradingState();

  @override
  List<Object?> get props => [];
}

class TradingInitial extends TradingState {}

class TradingLoading extends TradingState {}

class TradingLoadedState extends TradingState {
  final Wallet wallet;
  final List<Holding> holdings;
  final List<TradeOrder> orders;

  const TradingLoadedState({
    required this.wallet,
    required this.holdings,
    required this.orders,
  });

  @override
  List<Object?> get props => [
    wallet,
    holdings,
    orders,
  ];
}

class TradingSubmitting extends TradingState {}

class TradingOrderSuccess extends TradingState {
  final TradeOrder order;
  final Wallet wallet;
  final List<Holding> holdings;
  final List<TradeOrder> orders;

  const TradingOrderSuccess({
    required this.order,
    required this.wallet,
    required this.holdings,
    required this.orders,
  });

  @override
  List<Object?> get props => [
    order,
    wallet,
    holdings,
    orders,
  ];
}

class TradingError extends TradingState {
  final String message;

  const TradingError(this.message);

  @override
  List<Object?> get props => [message];
}
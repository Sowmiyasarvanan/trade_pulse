import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/trading_repository.dart';
import 'trading_event.dart';
import 'trading_state.dart';

class TradingBloc extends Bloc<TradingEvent, TradingState> {
  final TradingRepository repository;

  TradingBloc(this.repository) : super(TradingInitial()) {
    on<TradingLoaded>(_onLoaded);
    on<TradingOrderSubmitted>(_onOrderSubmitted);
  }

  Future<void> _onLoaded(
      TradingLoaded event,
      Emitter<TradingState> emit,
      ) async {
    emit(TradingLoading());

    try {
      final wallet = await repository.getWallet();
      final holdings = await repository.getHoldings();
      final orders = await repository.getOrders();

      emit(
        TradingLoadedState(
          wallet: wallet,
          holdings: holdings,
          orders: orders,
        ),
      );
    } catch (e) {
      emit(TradingError(e.toString()));
    }
  }

  Future<void> _onOrderSubmitted(
      TradingOrderSubmitted event,
      Emitter<TradingState> emit,
      ) async {
    emit(TradingSubmitting());

    try {
      final order = await repository.executeOrder(
        symbol: event.symbol,
        side: event.side,
        quantity: event.quantity,
        executionPricePaise: event.executionPricePaise,
      );

      final wallet = await repository.getWallet();
      final holdings = await repository.getHoldings();
      final orders = await repository.getOrders();

      emit(
        TradingOrderSuccess(
          order: order,
          wallet: wallet,
          holdings: holdings,
          orders: orders,
        ),
      );
    } catch (e) {
      emit(TradingError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
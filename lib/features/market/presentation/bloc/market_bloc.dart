
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/market_repository.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository repository;

  StreamSubscription? _subscription;

  MarketBloc(this.repository) : super(MarketInitial()) {
    on<MarketStarted>(_onStarted);
    on<MarketTickReceived>(_onTickReceived);
    on<MarketStopped>(_onStopped);
  }

  Future<void> _onStarted(
      MarketStarted event,
      Emitter<MarketState> emit,
      ) async {
    if (_subscription != null) return;

    emit(MarketLoading());

    try {
      await repository.initialize();

      // Subscribe before starting the feed.
      _subscription = repository.priceStream.listen(
            (stock) {
          if (!isClosed) {
            add(MarketTickReceived(stock));
          }
        },
        onError: (error) {
          if (!isClosed) {
            addError(error);
          }
        },
      );

      emit(
        MarketLoaded(repository.currentPrices),
      );

      repository.start();
    } catch (e) {
      emit(MarketError(e.toString()));
    }
  }

  void _onTickReceived(
      MarketTickReceived event,
      Emitter<MarketState> emit,
      ) {
    if (state is! MarketLoaded) return;

    final current = (state as MarketLoaded).stocks;

    final updated = Map<String, dynamic>.from(current);
    updated[event.stock.symbol] = event.stock;

    emit(
      MarketLoaded(
        Map<String, dynamic>.unmodifiable(updated)
            .cast<String, dynamic>()
            .cast(),
      ),
    );
  }

  Future<void> _onStopped(
      MarketStopped event,
      Emitter<MarketState> emit,
      ) async {
    await _subscription?.cancel();
    _subscription = null;

    repository.stop();

    emit(MarketInitial());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    repository.stop();

    return super.close();
  }
}

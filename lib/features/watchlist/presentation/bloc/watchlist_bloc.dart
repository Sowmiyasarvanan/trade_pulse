
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/watchlist_repository.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository repository;

  WatchlistBloc(this.repository) : super(WatchlistInitial()) {
    on<WatchlistLoadedEvent>((event, emit) async {
      await _load(emit);
    });

    on<WatchlistCreated>((event, emit) async {
      try {
        final name = event.name.trim();

        if (name.isEmpty) return;

        await repository.createWatchlist(name);
        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<WatchlistRenamed>((event, emit) async {
      try {
        final name = event.name.trim();

        if (name.isEmpty) return;

        await repository.renameWatchlist(event.id, name);
        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<WatchlistDeleted>((event, emit) async {
      try {
        await repository.deleteWatchlist(event.id);
        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<WatchlistStockAdded>((event, emit) async {
      try {
        await repository.addStock(
          event.watchlistId,
          event.symbol,
        );

        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<WatchlistStockRemoved>((event, emit) async {
      try {
        await repository.removeStock(
          event.watchlistId,
          event.symbol,
        );

        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });

    on<WatchlistReordered>((event, emit) async {
      try {
        await repository.reorderStocks(
          event.watchlistId,
          event.symbols,
        );

        await _load(emit);
      } catch (e) {
        emit(WatchlistError(e.toString()));
      }
    });
  }

  Future<void> _load(Emitter<WatchlistState> emit) async {
    try {
      final watchlists = await repository.getWatchlists();

      emit(WatchlistLoaded(watchlists));
    } catch (e) {
      emit(WatchlistError(e.toString()));
    }
  }
}

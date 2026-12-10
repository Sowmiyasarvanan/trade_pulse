
import 'package:equatable/equatable.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

class WatchlistLoadedEvent extends WatchlistEvent {}

class WatchlistCreated extends WatchlistEvent {
  final String name;

  const WatchlistCreated(this.name);

  @override
  List<Object?> get props => [name];
}

class WatchlistRenamed extends WatchlistEvent {
  final int id;
  final String name;

  const WatchlistRenamed(this.id, this.name);

  @override
  List<Object?> get props => [id, name];
}

class WatchlistDeleted extends WatchlistEvent {
  final int id;

  const WatchlistDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class WatchlistStockAdded extends WatchlistEvent {
  final int watchlistId;
  final String symbol;

  const WatchlistStockAdded(this.watchlistId, this.symbol);

  @override
  List<Object?> get props => [watchlistId, symbol];
}

class WatchlistStockRemoved extends WatchlistEvent {
  final int watchlistId;
  final String symbol;

  const WatchlistStockRemoved(this.watchlistId, this.symbol);

  @override
  List<Object?> get props => [watchlistId, symbol];
}

class WatchlistReordered extends WatchlistEvent {
  final int watchlistId;
  final List<String> symbols;

  const WatchlistReordered(this.watchlistId, this.symbols);

  @override
  List<Object?> get props => [watchlistId, symbols];
}


import 'package:equatable/equatable.dart';

class StockWatchlist extends Equatable {
  final int? id;
  final String name;
  final List<String> symbols;

  const StockWatchlist({
    this.id,
    required this.name,
    required this.symbols,
  });

  StockWatchlist copyWith({
    int? id,
    String? name,
    List<String>? symbols,
  }) {
    return StockWatchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  @override
  List<Object?> get props => [id, name, symbols];
}

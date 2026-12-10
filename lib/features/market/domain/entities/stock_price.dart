
import 'package:equatable/equatable.dart';

class StockPrice extends Equatable {
  final String symbol;
  final String name;
  final int ltpPaise;
  final int previousClosePaise;

  const StockPrice({
    required this.symbol,
    required this.name,
    required this.ltpPaise,
    required this.previousClosePaise,
  });

  int get changePaise => ltpPaise - previousClosePaise;

  double get changePercentage {
    if (previousClosePaise == 0) return 0;

    return (changePaise / previousClosePaise) * 100;
  }

  bool get isPositive => changePaise >= 0;

  StockPrice copyWith({
    int? ltpPaise,
    int? previousClosePaise,
  }) {
    return StockPrice(
      symbol: symbol,
      name: name,
      ltpPaise: ltpPaise ?? this.ltpPaise,
      previousClosePaise:
      previousClosePaise ?? this.previousClosePaise,
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    name,
    ltpPaise,
    previousClosePaise,
  ];
}

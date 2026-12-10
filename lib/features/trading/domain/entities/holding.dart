import 'package:equatable/equatable.dart';

class Holding extends Equatable {
  final String symbol;
  final int quantity;
  final int avgBuyPricePaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgBuyPricePaise,
  });

  int get investedValuePaise =>
      quantity * avgBuyPricePaise;

  int currentValuePaise(int ltpPaise) =>
      quantity * ltpPaise;

  int profitLossPaise(int ltpPaise) =>
      currentValuePaise(ltpPaise) - investedValuePaise;

  double profitLossPercentage(int ltpPaise) {
    if (investedValuePaise == 0) return 0;

    return profitLossPaise(ltpPaise) /
        investedValuePaise *
        100;
  }

  @override
  List<Object?> get props => [
    symbol,
    quantity,
    avgBuyPricePaise,
  ];
}
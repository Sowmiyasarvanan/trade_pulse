
class Holding {
  final String symbol;
  final int quantity;
  final int avgBuyPricePaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgBuyPricePaise,
  });

  int get investedValuePaise => quantity * avgBuyPricePaise;

  int currentValuePaise(int ltpPaise) {
    return quantity * ltpPaise;
  }

  int profitLossPaise(int ltpPaise) {
    return currentValuePaise(ltpPaise) - investedValuePaise;
  }

  double profitLossPercentage(int ltpPaise) {
    if (investedValuePaise == 0) return 0;

    return (profitLossPaise(ltpPaise) /
        investedValuePaise) *
        100;
  }
}

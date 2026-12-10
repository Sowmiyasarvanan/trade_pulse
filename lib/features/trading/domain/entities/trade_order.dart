import 'package:equatable/equatable.dart';

enum OrderSide { buy, sell }

class TradeOrder extends Equatable {
  final int? id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int orderValuePaise;
  final String createdAt;

  const TradeOrder({
    this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.orderValuePaise,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPricePaise,
    orderValuePaise,
    createdAt,
  ];
}
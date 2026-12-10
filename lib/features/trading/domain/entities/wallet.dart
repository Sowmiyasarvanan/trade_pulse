import 'package:equatable/equatable.dart';

class Wallet extends Equatable {
  final int balancePaise;

  const Wallet({
    required this.balancePaise,
  });

  @override
  List<Object?> get props => [balancePaise];
}
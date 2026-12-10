import 'package:flutter/material.dart';

import '../../domain/entities/trade_order.dart';

class OrderSideSelector extends StatelessWidget {
  final OrderSide selectedSide;
  final ValueChanged<OrderSide> onChanged;

  const OrderSideSelector({
    super.key,
    required this.selectedSide,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _sideButton(
            context,
            side: OrderSide.buy,
            label: 'BUY',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _sideButton(
            context,
            side: OrderSide.sell,
            label: 'SELL',
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _sideButton(
      BuildContext context, {
        required OrderSide side,
        required String label,
        required Color color,
      }) {
    final selected = selectedSide == side;

    return FilledButton(
      onPressed: () => onChanged(side),
      style: FilledButton.styleFrom(
        backgroundColor:
        selected ? color : color.withValues(alpha: 0.12),
        foregroundColor: selected ? Colors.white : color,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
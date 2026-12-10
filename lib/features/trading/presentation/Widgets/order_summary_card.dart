import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';

class OrderSummaryCard extends StatelessWidget {
  final int ltpPaise;
  final int quantity;

  const OrderSummaryCard({
    super.key,
    required this.ltpPaise,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final total = ltpPaise * quantity;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _summaryRow(
              'Market Price',
              CurrencyFormatter.formatPaise(ltpPaise),
            ),
            const SizedBox(height: 12),
            _summaryRow(
              'Quantity',
              quantity.toString(),
            ),
            const Divider(height: 24),
            _summaryRow(
              'Estimated Order Value',
              CurrencyFormatter.formatPaise(total),
              isBold: true,
            ),
            const SizedBox(height: 6),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Estimated value excludes any applicable charges.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
      String label,
      String value, {
        bool isBold = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: TextStyle(
            fontWeight:
            isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
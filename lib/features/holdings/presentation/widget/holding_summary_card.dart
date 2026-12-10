
import 'package:flutter/material.dart';

class HoldingSummaryCard extends StatelessWidget {
  final int investedValuePaise;
  final int currentValuePaise;
  final int profitLossPaise;
  final double profitLossPercentage;

  const HoldingSummaryCard({
    super.key,
    required this.investedValuePaise,
    required this.currentValuePaise,
    required this.profitLossPaise,
    required this.profitLossPercentage,
  });

  String _formatCurrency(int paise) {
    final value = paise.abs() / 100;
    return '₹${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isProfit = profitLossPaise >= 0;
    final color = isProfit ? Colors.greenAccent : Colors.redAccent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF263B61),
            Color(0xFF17263E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Portfolio Value',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatCurrency(currentValuePaise),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                isProfit ? Icons.trending_up : Icons.trending_down,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${isProfit ? '+' : '-'}${_formatCurrency(profitLossPaise)}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${isProfit ? '+' : '-'}${profitLossPercentage.abs().toStringAsFixed(2)}%)',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildValue(
                  'Invested Value',
                  _formatCurrency(investedValuePaise),
                ),
              ),
              Expanded(
                child: _buildValue(
                  'Current Value',
                  _formatCurrency(currentValuePaise),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValue(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

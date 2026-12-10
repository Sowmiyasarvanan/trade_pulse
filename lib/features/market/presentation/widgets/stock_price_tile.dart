
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/stock_price.dart';

class StockPriceTile extends StatelessWidget {
  final StockPrice stock;

  const StockPriceTile({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final isGain = stock.changePaise >= 0;

    final color = isGain
        ? AppColors.greenGain
        : AppColors.redLoss;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 5,
      ),
      child: ListTile(
        title: Text(
          stock.symbol,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(stock.name),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.formatPaise(stock.ltpPaise),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${CurrencyFormatter.formatPaise(stock.changePaise)} '
                  '(${CurrencyFormatter.formatPercentage(stock.changePercentage)})',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

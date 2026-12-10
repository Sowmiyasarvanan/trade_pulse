import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';

import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';

import '../../domain/entities/trade_order.dart';
import '../bloc/trading_bloc.dart';
import '../bloc/trading_event.dart';
import '../bloc/trading_state.dart';
import '../widgets/order_side_selector.dart';
import '../widgets/order_summary_card.dart';

class TradingScreen extends StatefulWidget {
  final String symbol;

  const TradingScreen({
    super.key,
    required this.symbol,
  });

  @override
  State<TradingScreen> createState() => _TradingScreenState();
}

class _TradingScreenState extends State<TradingScreen> {
  final TextEditingController _quantityController =
  TextEditingController(text: '1');

  OrderSide selectedSide = OrderSide.buy;

  int get quantity =>
      int.tryParse(_quantityController.text.trim()) ?? 0;

  @override
  void initState() {
    super.initState();

    context.read<TradingBloc>().add(const TradingLoaded());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _submitOrder(int ltpPaise) {
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid quantity'),
        ),
      );
      return;
    }

    if (ltpPaise <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Market price is not available'),
        ),
      );
      return;
    }

    context.read<TradingBloc>().add(
      TradingOrderSubmitted(
        symbol: widget.symbol,
        side: selectedSide,
        quantity: quantity,
        executionPricePaise: ltpPaise,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.symbol} Order'),
      ),
      body: BlocConsumer<TradingBloc, TradingState>(
        listener: (context, state) {
          if (state is TradingOrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${state.order.side == OrderSide.buy ? 'Buy' : 'Sell'} order executed successfully',
                ),
                backgroundColor: Colors.green,
              ),
            );

            _quantityController.text = '1';

            context.read<TradingBloc>().add(
              const TradingLoaded(),
            );
          }

          if (state is TradingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );

            context.read<TradingBloc>().add(
              const TradingLoaded(),
            );
          }
        },
        builder: (context, tradingState) {
          if (tradingState is TradingInitial ||
              tradingState is TradingLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (tradingState is TradingError) {
            return Center(
              child: Text(tradingState.message),
            );
          }

          final loaded = tradingState is TradingLoadedState
              ? tradingState
              : tradingState is TradingOrderSuccess
              ? TradingLoadedState(
            wallet: tradingState.wallet,
            holdings: tradingState.holdings,
            orders: tradingState.orders,
          )
              : null;

          if (loaded == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final wallet = loaded.wallet;

          final matchingHoldings = loaded.holdings
              .where((h) => h.symbol == widget.symbol);

          final holding = matchingHoldings.isEmpty
              ? null
              : matchingHoldings.first;

          return BlocSelector<MarketBloc, MarketState, int>(
            selector: (marketState) {
              if (marketState is MarketLoaded) {
                return marketState.stocks[widget.symbol]?.ltpPaise ?? 0;
              }

              return 0;
            },
            builder: (context, ltpPaise) {
              final orderValue = quantity * ltpPaise;

              final availableQuantity = holding?.quantity ?? 0;

              final hasSufficientWallet =
                  wallet.balancePaise >= orderValue;

              final hasSufficientHolding =
                  availableQuantity >= quantity;

              final isValidQuantity = quantity > 0;

              final canSubmit = ltpPaise > 0 &&
                  isValidQuantity &&
                  (selectedSide == OrderSide.buy
                      ? hasSufficientWallet
                      : hasSufficientHolding);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live market price
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.symbol,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Live Market Price',
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ltpPaise > 0
                                  ? CurrencyFormatter.formatPaise(
                                ltpPaise,
                              )
                                  : '--',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Buy / Sell
                    const Text(
                      'Order Type',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    OrderSideSelector(
                      selectedSide: selectedSide,
                      onChanged: (side) {
                        setState(() {
                          selectedSide = side;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Quantity
                    const Text(
                      'Quantity',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Enter quantity',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      onChanged: (_) {
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 20),

                    // Wallet balance
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.account_balance_wallet_outlined,
                        ),
                        title: const Text('Available Wallet Balance'),
                        trailing: Text(
                          CurrencyFormatter.formatPaise(
                            wallet.balancePaise,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // Holdings for selected stock
                    if (selectedSide == OrderSide.sell)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.inventory_2_outlined),
                          title: const Text('Available Holdings'),
                          trailing: Text(
                            '$availableQuantity shares',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Order summary
                    OrderSummaryCard(
                      ltpPaise: ltpPaise,
                      quantity: quantity,
                    ),

                    const SizedBox(height: 12),

                    if (isValidQuantity &&
                        selectedSide == OrderSide.buy &&
                        !hasSufficientWallet)
                      const Text(
                        'Insufficient wallet balance',
                        style: TextStyle(color: Colors.red),
                      ),

                    if (isValidQuantity &&
                        selectedSide == OrderSide.sell &&
                        !hasSufficientHolding)
                      Text(
                        'Insufficient holdings. Available: $availableQuantity',
                        style: const TextStyle(color: Colors.red),
                      ),

                    const SizedBox(height: 20),

                    // Execute order
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: canSubmit &&
                            tradingState is! TradingSubmitting
                            ? () => _submitOrder(ltpPaise)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor:
                          selectedSide == OrderSide.buy
                              ? Colors.green
                              : Colors.red,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                        ),
                        child: tradingState is TradingSubmitting
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          selectedSide == OrderSide.buy
                              ? 'BUY ${widget.symbol}'
                              : 'SELL ${widget.symbol}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
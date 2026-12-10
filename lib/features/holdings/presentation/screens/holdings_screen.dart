
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/stock_constants.dart';

import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';

import '../../../trading/domain/entities/holding.dart';
import '../../../trading/presentation/bloc/trading_bloc.dart';
import '../../../trading/presentation/bloc/trading_event.dart';
import '../../../trading/presentation/bloc/trading_state.dart';
import '../../../trading/presentation/screens/trading_screen.dart';
import '../widget/holding_stock_tile.dart';
import '../widget/holding_summary_card.dart';



enum HoldingsSort {
  name,
  currentValue,
  profitLoss,
}

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  HoldingsSort selectedSort = HoldingsSort.name;

  @override
  void initState() {
    super.initState();
    context.read<TradingBloc>().add(TradingLoaded());
  }

  List<Holding> _holdingsFromState(TradingState state) {
    if (state is TradingLoadedState) {
      return List<Holding>.from(state.holdings);
    }

    if (state is TradingOrderSuccess) {
      return List<Holding>.from(state.holdings);
    }

    return [];
  }

  void _sortHoldings(
      List<Holding> holdings,
      Map<String, dynamic> prices,
      ) {
    switch (selectedSort) {
      case HoldingsSort.name:
        holdings.sort(
              (a, b) => a.symbol.compareTo(b.symbol),
        );
        break;

      case HoldingsSort.currentValue:
        holdings.sort((a, b) {
          final aLtp = prices[a.symbol]?.ltpPaise ?? 0;
          final bLtp = prices[b.symbol]?.ltpPaise ?? 0;

          return b.currentValuePaise(bLtp)
              .compareTo(a.currentValuePaise(aLtp));
        });
        break;

      case HoldingsSort.profitLoss:
        holdings.sort((a, b) {
          final aLtp = prices[a.symbol]?.ltpPaise ?? 0;
          final bLtp = prices[b.symbol]?.ltpPaise ?? 0;

          return b.profitLossPaise(bLtp)
              .compareTo(a.profitLossPaise(aLtp));
        });
        break;
    }
  }

  void _openTrading(String symbol) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TradingScreen(symbol: symbol),
      ),
    ).then((_) {
      if (mounted) {
        context.read<TradingBloc>().add(TradingLoaded());
      }
    });
  }

  String _formatCurrency(int paise) {
    return '₹${(paise.abs() / 100).toStringAsFixed(2)}';
  }

  String _sortLabel(HoldingsSort sort) {
    switch (sort) {
      case HoldingsSort.name:
        return 'Stock Name';
      case HoldingsSort.currentValue:
        return 'Current Value';
      case HoldingsSort.profitLoss:
        return 'Profit / Loss';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        elevation: 0,
        title: const Text(
          'My Holdings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.read<TradingBloc>().add(TradingLoaded());
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: BlocBuilder<TradingBloc, TradingState>(
        builder: (context, tradingState) {
          if (tradingState is TradingInitial ||
              tradingState is TradingLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (tradingState is TradingError) {
            return Center(
              child: Text(
                tradingState.message,
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final holdings = _holdingsFromState(tradingState);

          return BlocBuilder<MarketBloc, MarketState>(
            builder: (context, marketState) {
              final prices = marketState is MarketLoaded
                  ? marketState.stocks
                  : <String, dynamic>{};

              final investedValue = holdings.fold<int>(
                0,
                    (total, holding) =>
                total + holding.investedValuePaise,
              );

              final currentValue = holdings.fold<int>(
                0,
                    (total, holding) {
                  final ltp =
                      prices[holding.symbol]?.ltpPaise ?? 0;

                  return total + holding.currentValuePaise(ltp);
                },
              );

              final profitLoss = currentValue - investedValue;

              final profitPercentage = investedValue == 0
                  ? 0.0
                  : (profitLoss / investedValue) * 100;

              _sortHoldings(holdings, prices);

              if (holdings.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TradingBloc>().add(TradingLoaded());
                    await Future.delayed(
                      const Duration(milliseconds: 500),
                    );
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 140),
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Colors.white38,
                        size: 65,
                      ),
                      SizedBox(height: 18),
                      Center(
                        child: Text(
                          'No Holdings Yet',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Your purchased stocks will appear here.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<TradingBloc>().add(TradingLoaded());
                  await Future.delayed(
                    const Duration(milliseconds: 500),
                  );
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    HoldingSummaryCard(
                      investedValuePaise: investedValue,
                      currentValuePaise: currentValue,
                      profitLossPaise: profitLoss,
                      profitLossPercentage: profitPercentage,
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Stocks',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        PopupMenuButton<HoldingsSort>(
                          initialValue: selectedSort,
                          color: const Color(0xFF1B2638),
                          onSelected: (value) {
                            setState(() {
                              selectedSort = value;
                            });
                          },
                          itemBuilder: (context) => HoldingsSort.values
                              .map(
                                (sort) => PopupMenuItem(
                              value: sort,
                              child: Text(
                                _sortLabel(sort),
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B2638),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.sort,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _sortLabel(selectedSort),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    ...holdings.map((holding) {
                      final ltp =
                          prices[holding.symbol]?.ltpPaise ?? 0;

                      final value =
                      holding.currentValuePaise(ltp);

                      final pnl =
                      holding.profitLossPaise(ltp);

                      final percentage =
                      holding.profitLossPercentage(ltp);

                      final stock =
                      StockConstants.getStock(holding.symbol);

                      final companyName =
                          stock['name']?.toString() ?? holding.symbol;

                      return HoldingStockTile(
                        key: ValueKey(holding.symbol),
                        symbol: holding.symbol,
                        companyName: companyName,
                        quantity: holding.quantity,
                        averagePrice: _formatCurrency(
                          holding.avgBuyPricePaise,
                        ),
                        ltp: _formatCurrency(ltp),
                        currentValue: _formatCurrency(value),
                        profitLoss:
                        '${pnl >= 0 ? '+' : '-'}${_formatCurrency(pnl)}',
                        profitLossPercentage:
                        percentage.abs().toStringAsFixed(2),
                        isProfit: pnl >= 0,
                        onTap: () => _openTrading(holding.symbol),
                      );
                    }),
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

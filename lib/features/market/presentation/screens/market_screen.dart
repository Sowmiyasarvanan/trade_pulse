
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/market_bloc.dart';
import '../bloc/market_event.dart';
import '../bloc/market_state.dart';
import '../widgets/stock_price_tile.dart';

import '../../../trading/presentation/screens/trading_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String searchQuery = '';

  void _openTrading(String symbol) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TradingScreen(
          symbol: symbol,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TradePulse Market'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<MarketBloc>().add(MarketStarted());
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim().toUpperCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search stocks...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<MarketBloc, MarketState>(
              builder: (context, state) {
                if (state is MarketLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is MarketLoaded) {
                  final stocks = state.stocks.values.where((stock) {
                    return stock.symbol.contains(searchQuery) ||
                        stock.name.toUpperCase().contains(searchQuery);
                  }).toList();

                  if (stocks.isEmpty) {
                    return const Center(
                      child: Text('No stocks found'),
                    );
                  }

                  return ListView.builder(
                    itemCount: stocks.length,
                    itemBuilder: (context, index) {
                      final stock = stocks[index];

                      return InkWell(
                        key: ValueKey(stock.symbol),
                        onTap: () {
                          _openTrading(stock.symbol);
                        },
                        child: StockPriceTile(
                          stock: stock,
                        ),
                      );
                    },
                  );
                }

                if (state is MarketError) {
                  return Center(
                    child: Text(state.message),
                  );
                }

                return const Center(
                  child: Text('Loading market...'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

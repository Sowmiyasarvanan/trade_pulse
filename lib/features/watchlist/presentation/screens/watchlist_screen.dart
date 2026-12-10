
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/stock_constants.dart';
import '../../../../core/utils/currency_formatter.dart';

import '../../../market/domain/entities/stock_price.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';

import '../../../trading/presentation/screens/trading_screen.dart';

import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  int? selectedId;

  @override
  void initState() {
    super.initState();
    context.read<WatchlistBloc>().add(WatchlistLoadedEvent());
  }

  // Create or rename watchlist
  Future<String?> _askName({
    String title = 'Create Watchlist',
    String initialValue = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _WatchlistNameDialog(
          title: title,
          initialValue: initialValue,
        );
      },
    );
  }

  // Navigate to Trading screen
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

  // Add stocks to watchlist
  Future<void> _showStockPicker(int watchlistId) async {
    final existing = context.read<WatchlistBloc>().state;

    final currentSymbols = existing is WatchlistLoaded
        ? existing.watchlists
        .firstWhere((w) => w.id == watchlistId)
        .symbols
        : <String>[];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.7,
            child: ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Add Stocks',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...StockConstants.stocks.map((stock) {
                  final symbol = stock['symbol'] as String;
                  final alreadyAdded =
                  currentSymbols.contains(symbol);

                  return ListTile(
                    title: Text(symbol),
                    subtitle: Text(stock['name'] as String),
                    trailing: alreadyAdded
                        ? const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    )
                        : const Icon(Icons.add_circle_outline),
                    enabled: !alreadyAdded,
                    onTap: () {
                      context.read<WatchlistBloc>().add(
                        WatchlistStockAdded(
                          watchlistId,
                          symbol,
                        ),
                      );

                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // Delete watchlist
  Future<void> _deleteWatchlist(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content: const Text(
          'All stocks in this watchlist will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<WatchlistBloc>().add(
        WatchlistDeleted(id),
      );

      setState(() {
        selectedId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Watchlists'),
        actions: [
          IconButton(
            tooltip: 'Create watchlist',
            icon: const Icon(Icons.add),
            onPressed: () async {
              final name = await _askName();

              if (name != null && mounted) {
                context.read<WatchlistBloc>().add(
                  WatchlistCreated(name),
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state is WatchlistInitial ||
              state is WatchlistLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is WatchlistError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is! WatchlistLoaded) {
            return const SizedBox.shrink();
          }

          final lists = state.watchlists;

          if (lists.isEmpty) {
            return const Center(
              child: Text('Create your first watchlist'),
            );
          }

          final selected = lists.any(
                (w) => w.id == selectedId,
          )
              ? lists.firstWhere(
                (w) => w.id == selectedId,
          )
              : lists.first;

          if (selectedId != selected.id) {
            selectedId = selected.id;
          }

          return Column(
            children: [
              // Watchlist selector
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: selected.id,
                        decoration: const InputDecoration(
                          labelText: 'Select Watchlist',
                          border: OutlineInputBorder(),
                        ),
                        items: lists.map((watchlist) {
                          return DropdownMenuItem<int>(
                            value: watchlist.id,
                            child: Text(watchlist.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedId = value;
                          });
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rename',
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final name = await _askName(
                          title: 'Rename Watchlist',
                          initialValue: selected.name,
                        );

                        if (name != null && mounted) {
                          context.read<WatchlistBloc>().add(
                            WatchlistRenamed(
                              selected.id!,
                              name,
                            ),
                          );
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: lists.length > 1
                          ? () => _deleteWatchlist(
                        selected.id!,
                      )
                          : null,
                    ),
                  ],
                ),
              ),

              // Stock count and Add button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${selected.symbols.length} Stocks',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _showStockPicker(selected.id!),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Stock'),
                    ),
                  ],
                ),
              ),

              // Stock list
              Expanded(
                child: selected.symbols.isEmpty
                    ? const Center(
                  child: Text(
                    'No stocks in this watchlist',
                  ),
                )
                    : ReorderableListView.builder(
                  itemCount: selected.symbols.length,
                  onReorder: (oldIndex, newIndex) {
                    final symbols = [
                      ...selected.symbols,
                    ];

                    if (newIndex > oldIndex) {
                      newIndex--;
                    }

                    final item =
                    symbols.removeAt(oldIndex);

                    symbols.insert(newIndex, item);

                    context.read<WatchlistBloc>().add(
                      WatchlistReordered(
                        selected.id!,
                        symbols,
                      ),
                    );
                  },
                  itemBuilder: (context, index) {
                    final symbol =
                    selected.symbols[index];

                    return _WatchlistStockTile(
                      key: ValueKey(
                        '${selected.id}-$symbol',
                      ),
                      symbol: symbol,
                      onTap: () {
                        _openTrading(symbol);
                      },
                      onRemove: () {
                        context.read<WatchlistBloc>().add(
                          WatchlistStockRemoved(
                            selected.id!,
                            symbol,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Dialog controller lifecycle
class _WatchlistNameDialog extends StatefulWidget {
  final String title;
  final String initialValue;

  const _WatchlistNameDialog({
    required this.title,
    required this.initialValue,
  });

  @override
  State<_WatchlistNameDialog> createState() =>
      _WatchlistNameDialogState();
}

class _WatchlistNameDialogState
    extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.initialValue,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'Enter watchlist name',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (value) {
          final name = value.trim();

          if (name.isNotEmpty) {
            Navigator.pop(context, name);
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _controller.text.trim();

            if (name.isNotEmpty) {
              Navigator.pop(context, name);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// Individual stock tile with live market updates
class _WatchlistStockTile extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _WatchlistStockTile({
    super.key,
    required this.symbol,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketBloc, MarketState, StockPrice?>(
      selector: (state) {
        if (state is MarketLoaded) {
          return state.stocks[symbol];
        }

        return null;
      },
      builder: (context, stock) {
        final stockInfo =
        StockConstants.getStock(symbol);

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),
          child: ListTile(
            onTap: onTap,
            title: Text(
              symbol,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              stockInfo['name'] as String,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  crossAxisAlignment:
                  CrossAxisAlignment.end,
                  children: [
                    Text(
                      stock == null
                          ? '--'
                          : CurrencyFormatter.formatPaise(
                        stock.ltpPaise,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (stock != null)
                      Text(
                        '${stock.isPositive ? '+' : ''}'
                            '${CurrencyFormatter.formatPercentage(stock.changePercentage)}',
                        style: TextStyle(
                          color: stock.isPositive
                              ? Colors.green
                              : Colors.red,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                IconButton(
                  tooltip: 'Remove stock',
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.close,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

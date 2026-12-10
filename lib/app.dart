
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';

// Market
import 'features/market/presentation/bloc/market_bloc.dart';
import 'features/market/presentation/bloc/market_event.dart';
import 'features/market/presentation/screens/market_screen.dart';

// Watchlist
import 'features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'features/watchlist/presentation/bloc/watchlist_event.dart';
import 'features/watchlist/presentation/screens/watchlist_screen.dart';

// Trading
import 'features/trading/presentation/bloc/trading_bloc.dart';
import 'features/holdings/presentation/screens/holdings_screen.dart';
class TradePulseApp extends StatelessWidget {
  const TradePulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Market BLoC
        BlocProvider<MarketBloc>(
          create: (_) => sl<MarketBloc>()
            ..add(MarketStarted()),
        ),

        // Watchlist BLoC
        BlocProvider<WatchlistBloc>(
          create: (_) => sl<WatchlistBloc>()
            ..add(WatchlistLoadedEvent()),
        ),

        // Trading BLoC
        BlocProvider<TradingBloc>(
          create: (_) => sl<TradingBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'TradePulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = [
    const MarketScreen(),
    const WatchlistScreen(),
    const HoldingsScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Holdings',
          ),
        ],
      ),
    );
  }
}

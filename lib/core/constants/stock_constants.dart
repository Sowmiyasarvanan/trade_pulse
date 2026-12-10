
class StockConstants {
  StockConstants._();

  static const List<Map<String, dynamic>> stocks = [
    {
      'symbol': 'RELIANCE',
      'name': 'Reliance Industries',
      'pricePaise': 145050,
    },
    {
      'symbol': 'TCS',
      'name': 'Tata Consultancy Services',
      'pricePaise': 325075,
    },
    {
      'symbol': 'INFY',
      'name': 'Infosys',
      'pricePaise': 165025,
    },
    {
      'symbol': 'HDFCBANK',
      'name': 'HDFC Bank',
      'pricePaise': 172050,
    },
    {
      'symbol': 'ICICIBANK',
      'name': 'ICICI Bank',
      'pricePaise': 128025,
    },
    {
      'symbol': 'SBIN',
      'name': 'State Bank of India',
      'pricePaise': 85050,
    },
    {
      'symbol': 'ITC',
      'name': 'ITC Limited',
      'pricePaise': 42075,
    },
    {
      'symbol': 'LT',
      'name': 'Larsen & Toubro',
      'pricePaise': 345025,
    },
    {
      'symbol': 'BHARTIARTL',
      'name': 'Bharti Airtel',
      'pricePaise': 168050,
    },
    {
      'symbol': 'AXISBANK',
      'name': 'Axis Bank',
      'pricePaise': 115075,
    },
  ];

  static Map<String, dynamic> getStock(String symbol) {
    return stocks.firstWhere(
          (stock) => stock['symbol'] == symbol,
    );
  }
}

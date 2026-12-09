import 'package:trading_app/features/market/domain/models/stock.dart';

/// Central static definition of the 10 supported stocks in 021 Trading App.
class StockConstants {
  StockConstants._();

  static const List<Stock> initialStocks = [
    Stock(
      symbol: 'RELIANCE',
      name: 'Reliance Industries Ltd.',
      sector: 'Energy & Conglomerate',
      initialPriceInPaise: 245000, // ₹ 2,450.00
    ),
    Stock(
      symbol: 'TCS',
      name: 'Tata Consultancy Services',
      sector: 'IT Services',
      initialPriceInPaise: 382000, // ₹ 3,820.00
    ),
    Stock(
      symbol: 'INFY',
      name: 'Infosys Limited',
      sector: 'IT Services',
      initialPriceInPaise: 154000, // ₹ 1,540.00
    ),
    Stock(
      symbol: 'HDFCBANK',
      name: 'HDFC Bank Ltd.',
      sector: 'Banking & Financial',
      initialPriceInPaise: 165000, // ₹ 1,650.00
    ),
    Stock(
      symbol: 'ICICIBANK',
      name: 'ICICI Bank Ltd.',
      sector: 'Banking & Financial',
      initialPriceInPaise: 102000, // ₹ 1,020.00
    ),
    Stock(
      symbol: 'SBIN',
      name: 'State Bank of India',
      sector: 'Banking & Financial',
      initialPriceInPaise: 77500, // ₹ 775.00
    ),
    Stock(
      symbol: 'ITC',
      name: 'ITC Limited',
      sector: 'FMCG',
      initialPriceInPaise: 43500, // ₹ 435.00
    ),
    Stock(
      symbol: 'LT',
      name: 'Larsen & Toubro Ltd.',
      sector: 'Engineering & Construction',
      initialPriceInPaise: 356000, // ₹ 3,560.00
    ),
    Stock(
      symbol: 'BHARTIARTL',
      name: 'Bharti Airtel Ltd.',
      sector: 'Telecommunications',
      initialPriceInPaise: 121000, // ₹ 1,210.00
    ),
    Stock(
      symbol: 'AXISBANK',
      name: 'Axis Bank Ltd.',
      sector: 'Banking & Financial',
      initialPriceInPaise: 111000, // ₹ 1,110.00
    ),
  ];

  static Map<String, Stock> get stockMap => {
        for (final stock in initialStocks) stock.symbol: stock,
      };
}
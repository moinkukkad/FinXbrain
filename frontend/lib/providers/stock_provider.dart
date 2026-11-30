import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/tradingview_service.dart';
import '../services/api_service.dart';

class StockModel {
  final String symbol;
  final String companyName;
  double price;
  double previousClose;
  final bool isIndex;
  bool isVerified;

  StockModel({
    required this.symbol,
    required this.companyName,
    required this.price,
    required this.previousClose,
    this.isIndex = false,
    this.isVerified = false,
  });

  double get change => price - previousClose;
  double get changePercent => (change / previousClose) * 100;
  bool get isPositive => change >= 0;
}

class CommodityModel {
  final String name;
  final String unit;
  double price;
  double previousClose;
  final Color iconColor;

  CommodityModel({
    required this.name,
    required this.unit,
    required this.price,
    required this.previousClose,
    required this.iconColor,
  });

  double get change => price - previousClose;
  double get changePercent => (change / previousClose) * 100;
  bool get isPositive => change >= 0;
}

class FundModel {
  final String name;
  final String matchedSchemeName;
  final String schemeCode;
  final String category;
  final int stars;
  final String aum;
  double nav;
  double r1y;
  double r3y;
  double r5y;

  FundModel({
    required this.name,
    this.matchedSchemeName = '',
    this.schemeCode = '',
    required this.category,
    required this.stars,
    required this.aum,
    this.nav = 0.0,
    required this.r1y,
    required this.r3y,
    required this.r5y,
  });
}

class StockProvider with ChangeNotifier {
  List<StockModel> _stocks = [];
  List<CommodityModel> _commodities = [];
  List<FundModel> _funds = [];
  String? _fundsFetchedAtUtc;
  bool _isLoadingFunds = false;
  
  String? get fundsFetchedAtUtc => _fundsFetchedAtUtc;
  bool get isLoadingFunds => _isLoadingFunds;
  
  Timer? _ticker;
  final Random _rnd = Random();
  final TradingViewService _tvService = TradingViewService();

  List<StockModel> get stocks => _stocks.where((s) => !s.isIndex).toList();
  List<StockModel> get indices => _stocks.where((s) => s.isIndex).toList();
  List<CommodityModel> get commodities => _commodities;
  List<FundModel> get funds => _funds;

  StockProvider() {
    _initStocks();
    _startLiveTicker();
    _connectTradingView();
    _fetchMutualFunds();
  }

  Future<void> _fetchMutualFunds() async {
    _isLoadingFunds = true;
    notifyListeners();
    
    final api = ApiService(); // requires import '../services/api_service.dart';
    final result = await api.getMutualFunds();
    
    if (result['success'] == true) {
      final data = result['data'];
      _fundsFetchedAtUtc = data['fetched_at_utc'];
      
      if (data['funds'] != null) {
        final List<dynamic> fundsList = data['funds'];
        _funds = fundsList.map((f) => FundModel(
          name: f['short_name'] ?? 'Unknown',
          matchedSchemeName: f['matched_scheme_name'] ?? '',
          schemeCode: f['scheme_code'] ?? '',
          category: f['category'] ?? 'Equity',
          stars: f['stars'] ?? 0,
          aum: f['aum'] ?? '₹0Cr',
          nav: (f['nav'] as num?)?.toDouble() ?? 0.0,
          r1y: (f['r1y'] as num?)?.toDouble() ?? 0.0,
          r3y: (f['r3y'] as num?)?.toDouble() ?? 0.0,
          r5y: (f['r5y'] as num?)?.toDouble() ?? 0.0,
        )).toList();
      }
    } else {
      // Fallback
      _initFallbackFunds();
    }
    
    _isLoadingFunds = false;
    notifyListeners();
  }

  void _connectTradingView() {
    final symbols = _stocks.map((s) {
      if (s.symbol == 'NIFTY 50') return 'NSE:NIFTY';
      if (s.symbol == 'SENSEX') return 'BSE:SENSEX';
      if (s.symbol == 'BANK NIFTY') return 'NSE:BANKNIFTY';
      return 'NSE:${s.symbol}';
    }).toList();

    _tvService.connect(symbols);
    _tvService.priceStream.listen((data) {
      final tvSymbol = data['symbol'] as String; // e.g. NSE:RELIANCE
      final rawSymbol = tvSymbol.split(':').last;
      
      final index = _stocks.indexWhere((s) {
        if (s.symbol == 'NIFTY 50' && rawSymbol == 'NIFTY') return true;
        if (s.symbol == 'SENSEX' && rawSymbol == 'SENSEX') return true;
        if (s.symbol == 'BANK NIFTY' && rawSymbol == 'BANKNIFTY') return true;
        return s.symbol == rawSymbol;
      });

      if (index != -1) {
        if (data['price'] != null) {
          _stocks[index].price = data['price'].toDouble();
        }
        if (data['change'] != null) {
          // Re-adjust previousClose based on change
          _stocks[index].previousClose = _stocks[index].price - data['change'].toDouble();
        }
        _stocks[index].isVerified = true;
        lastUpdated = DateTime.now();
        notifyListeners();
      }
    });
  }

  void _initStocks() {
    _stocks = [
      StockModel(symbol: 'NIFTY 50', companyName: 'NSE Index', price: 24398.70, previousClose: 23900.0, isIndex: true),
      StockModel(symbol: 'SENSEX', companyName: 'BSE Index', price: 79802.10, previousClose: 79100.0, isIndex: true),
      StockModel(symbol: 'BANK NIFTY', companyName: 'NSE Bank Index', price: 51234.0, previousClose: 51400.0, isIndex: true),
      
      StockModel(symbol: 'RELIANCE', companyName: 'Reliance Industries', price: 2847.50, previousClose: 2800.0),
      StockModel(symbol: 'TCS', companyName: 'Tata Consultancy Services', price: 3950.20, previousClose: 3980.0),
      StockModel(symbol: 'HDFCBANK', companyName: 'HDFC Bank Ltd', price: 1642.10, previousClose: 1600.0),
      StockModel(symbol: 'INFY', companyName: 'Infosys Ltd', price: 1432.80, previousClose: 1460.0),
      StockModel(symbol: 'ICICIBANK', companyName: 'ICICI Bank Ltd', price: 1120.40, previousClose: 1135.0),
      StockModel(symbol: 'WIPRO', companyName: 'Wipro Ltd', price: 492.30, previousClose: 475.0),
      StockModel(symbol: 'BAJFINANCE', companyName: 'Bajaj Finance Ltd', price: 7120.0, previousClose: 7280.0),
      StockModel(symbol: 'ITC', companyName: 'ITC Ltd', price: 420.50, previousClose: 418.0),
      StockModel(symbol: 'SBIN', companyName: 'State Bank of India', price: 745.20, previousClose: 730.0),
      StockModel(symbol: 'BHARTIARTL', companyName: 'Bharti Airtel Ltd', price: 1180.90, previousClose: 1150.0),
      StockModel(symbol: 'KOTAKBANK', companyName: 'Kotak Mahindra Bank', price: 1780.40, previousClose: 1790.0),
      StockModel(symbol: 'LT', companyName: 'Larsen & Toubro Ltd', price: 3450.80, previousClose: 3420.0),
      StockModel(symbol: 'ASIANPAINT', companyName: 'Asian Paints Ltd', price: 2890.10, previousClose: 2950.0),
      StockModel(symbol: 'AXISBANK', companyName: 'Axis Bank Ltd', price: 1045.60, previousClose: 1030.0),
      StockModel(symbol: 'MARUTI', companyName: 'Maruti Suzuki India', price: 10850.0, previousClose: 10700.0),
      StockModel(symbol: 'HINDUNILVR', companyName: 'Hindustan Unilever', price: 2450.30, previousClose: 2470.0),
      StockModel(symbol: 'SUNPHARMA', companyName: 'Sun Pharmaceutical', price: 1320.50, previousClose: 1300.0),
      StockModel(symbol: 'NTPC', companyName: 'NTPC Ltd', price: 310.40, previousClose: 305.0),
      StockModel(symbol: 'POWERGRID', companyName: 'Power Grid Corp', price: 285.60, previousClose: 290.0),
    ];

    _commodities = [
      CommodityModel(name: 'Gold 24K', unit: 'per 10g', price: 145260.0, previousClose: 145000.0, iconColor: const Color(0xFFFFD700)),
      CommodityModel(name: 'Gold 22K', unit: 'per 10g', price: 133150.0, previousClose: 133000.0, iconColor: const Color(0xFFFFC107)),
      CommodityModel(name: 'Silver', unit: 'per kg', price: 232000.0, previousClose: 232500.0, iconColor: const Color(0xFFC0C0C0)),
      CommodityModel(name: 'Crude Oil', unit: 'per barrel', price: 6550.0, previousClose: 6580.0, iconColor: const Color(0xFF424242)),
      CommodityModel(name: 'Natural Gas', unit: 'per mmBtu', price: 310.0, previousClose: 312.0, iconColor: const Color(0xFF00BCD4)),
      CommodityModel(name: 'Copper', unit: 'per kg', price: 1284.0, previousClose: 1290.0, iconColor: const Color(0xFFFF7043)),
    ];
  }

  void _initFallbackFunds() {
    if (_funds.isEmpty) {
      _funds = [
        FundModel(name: "Axis Bluechip Fund", category: "Equity", stars: 5, aum: "₹45,234Cr", r1y: 18.2, r3y: 14.5, r5y: 16.8),
        FundModel(name: "Mirae Asset Large Cap", category: "Equity", stars: 4, aum: "₹38,120Cr", r1y: 16.5, r3y: 13.2, r5y: 15.4),
        FundModel(name: "SBI Small Cap Fund", category: "Equity", stars: 5, aum: "₹22,450Cr", r1y: 32.4, r3y: 28.1, r5y: 24.6),
        FundModel(name: "HDFC Mid-Cap Opp", category: "Equity", stars: 4, aum: "₹56,780Cr", r1y: 28.7, r3y: 22.4, r5y: 20.1),
        FundModel(name: "ICICI Pru Corporate Bond", category: "Debt", stars: 5, aum: "₹18,200Cr", r1y: 7.8, r3y: 6.9, r5y: 7.2),
        FundModel(name: "SBI Equity Hybrid Fund", category: "Hybrid", stars: 4, aum: "₹45,000Cr", r1y: 14.5, r3y: 12.1, r5y: 11.5),
        FundModel(name: "Quant Active Fund", category: "ELSS", stars: 5, aum: "₹8,400Cr", r1y: 35.6, r3y: 30.2, r5y: 28.1),
      ];
    }
  }

  bool _isMarketOpen() {
    final now = DateTime.now();
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      return false;
    }
    
    // Strict list of actual NSE/BSE Trading Holidays (Market Closed)
    // The market remains OPEN on many regional/minor public holidays not listed here.
    final List<String> nseBseTradingHolidays = [
      '2026-01-26', // Republic Day
      '2026-03-03', // Maha Shivaratri
      '2026-03-24', // Holi
      '2026-04-14', // Ambedkar Jayanti / Mahavir Jayanti
      '2026-05-01', // Maharashtra Day
      '2026-06-25', // Muharram
      '2026-08-15', // Independence Day
      '2026-10-02', // Gandhi Jayanti
      '2026-10-19', // Dussehra
      '2026-11-08', // Diwali (Normal market closed, but Muhurat trading applies)
      '2026-11-24', // Gurunanak Jayanti
      '2026-12-25', // Christmas
    ];
    
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    if (nseBseTradingHolidays.contains(todayStr)) {
      // Exception: Muhurat Trading on Diwali (typically 6:15 PM to 7:15 PM)
      if (todayStr == '2026-11-08') {
        final int currentTimeInMinutes = now.hour * 60 + now.minute;
        final int muhuratOpen = 18 * 60 + 15; // 6:15 PM
        final int muhuratClose = 19 * 60 + 15; // 7:15 PM
        if (currentTimeInMinutes >= muhuratOpen && currentTimeInMinutes <= muhuratClose) {
          return true;
        }
      }
      return false; // Market is fully closed on this trading holiday
    }

    final int currentTimeInMinutes = now.hour * 60 + now.minute;
    final int marketOpenTime = 9 * 60 + 15; // 9:15 AM
    final int marketCloseTime = 15 * 60 + 30; // 3:30 PM
    return currentTimeInMinutes >= marketOpenTime && currentTimeInMinutes <= marketCloseTime;
  }

  int _tickCount = 0;

  void _startLiveTicker() {
    // Simulate live market ticking every 3 seconds for UI feeling
    _ticker = Timer.periodic(const Duration(seconds: 3), (timer) {
      _tickCount++;
      
      // Ticker simulates minor price changes only for offline commodities/funds now
      if (!_isMarketOpen()) return;
      
      bool changed = false;
      for (var stock in _stocks) {
        if (_rnd.nextDouble() > 0.4) {
          double changeFactor = (_rnd.nextDouble() * 0.004) - 0.002;
          stock.price = stock.price * (1 + changeFactor);
          changed = true;
        }
      }
      
      for (var comm in _commodities) {
        if (_rnd.nextDouble() > 0.4) {
          double changeFactor = (_rnd.nextDouble() * 0.004) - 0.002;
          comm.price = comm.price * (1 + changeFactor);
          changed = true;
        }
      }

      for (var fund in _funds) {
        if (_rnd.nextDouble() > 0.6) {
          fund.r1y += (_rnd.nextDouble() * 0.2) - 0.1;
          fund.r3y += (_rnd.nextDouble() * 0.2) - 0.1;
          fund.r5y += (_rnd.nextDouble() * 0.2) - 0.1;
          changed = true;
        }
      }

      if (changed) {
        notifyListeners();
      }
    });
  }

  DateTime? lastUpdated;



  List<StockModel> getTopGainers() {
    var list = stocks.where((s) => s.isPositive).toList();
    list.sort((a, b) => b.changePercent.compareTo(a.changePercent));
    return list.take(5).toList();
  }

  List<StockModel> getTopLosers() {
    var list = stocks.where((s) => !s.isPositive).toList();
    list.sort((a, b) => a.changePercent.compareTo(b.changePercent));
    return list.take(5).toList();
  }
  
  List<StockModel> searchStocks(String query) {
    if (query.isEmpty) return stocks;
    return stocks.where((s) => 
      s.symbol.toLowerCase().contains(query.toLowerCase()) || 
      s.companyName.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _tvService.disconnect();
    super.dispose();
  }
}

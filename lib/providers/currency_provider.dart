import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyProvider extends ChangeNotifier {
  static const String _currencyKey = 'app_currency';

  static const List<CurrencyOption> currencies = [
    CurrencyOption(code: 'TRY', symbol: '₺', name: 'Türk Lirası', flag: '🇹🇷'),
    CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar', flag: '🇺🇸'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro', flag: '🇪🇺'),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound', flag: '🇬🇧'),
    CurrencyOption(code: 'JPY', symbol: '¥', name: 'Japanese Yen', flag: '🇯🇵'),
    CurrencyOption(code: 'KRW', symbol: '₩', name: 'Korean Won', flag: '🇰🇷'),
    CurrencyOption(code: 'RUB', symbol: '₽', name: 'Russian Ruble', flag: '🇷🇺'),
    CurrencyOption(code: 'SAR', symbol: '﷼', name: 'Saudi Riyal', flag: '🇸🇦'),
  ];

  String _currencyCode = 'TRY';

  String get currencyCode => _currencyCode;
  String get symbol => currencies.firstWhere((c) => c.code == _currencyCode).symbol;

  CurrencyOption get selected =>
      currencies.firstWhere((c) => c.code == _currencyCode);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currencyCode = prefs.getString(_currencyKey) ?? 'TRY';
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
    notifyListeners();
  }

  String format(double value) {
    return '$symbol${value.toStringAsFixed(2)}';
  }
}

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;
  final String flag;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
    required this.flag,
  });
}

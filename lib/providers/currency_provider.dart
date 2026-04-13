import 'package:flutter/material.dart';

class CurrencyProvider extends ChangeNotifier {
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

  /// Verilen para birimi kodu ile tutarı biçimlendirir.
  static String format(double value, String currencyCode) {
    final option = currencies.firstWhere(
      (c) => c.code == currencyCode,
      orElse: () => currencies.first,
    );
    return '${option.symbol}${value.toStringAsFixed(2)}';
  }

  /// Koda göre sembol döner.
  static String symbolFor(String currencyCode) {
    return currencies
        .firstWhere(
          (c) => c.code == currencyCode,
          orElse: () => currencies.first,
        )
        .symbol;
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

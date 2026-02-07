import 'package:intl/intl.dart';

/// Currency formatting and helper utilities
class CurrencyHelper {
  CurrencyHelper._();

  /// Default currency symbol
  static const String defaultSymbol = '₹';

  /// Currency symbols map
  static const Map<String, String> currencySymbols = {
    'INR': '₹',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'CNY': '¥',
    'KRW': '₩',
    'RUB': '₽',
    'BRL': 'R\$',
    'AUD': 'A\$',
    'CAD': 'C\$',
    'SGD': 'S\$',
    'MYR': 'RM',
    'THB': '฿',
    'IDR': 'Rp',
    'VND': '₫',
    'PHP': '₱',
    'PKR': '₨',
    'BDT': '৳',
    'AED': 'د.إ',
    'SAR': '﷼',
    'TRY': '₺',
    'ZAR': 'R',
    'NGN': '₦',
    'KES': 'KSh',
    'EGP': 'E£',
  };

  /// Format currency with locale
  static String format(
    double amount, {
    String? currencyCode,
    String? locale,
    int decimalDigits = 0,
    bool showSymbol = true,
  }) {
    final code = currencyCode ?? 'INR';
    final symbol = currencySymbols[code] ?? defaultSymbol;

    final formatter = NumberFormat.currency(
      locale: locale ?? 'en_IN',
      symbol: showSymbol ? symbol : '',
      decimalDigits: decimalDigits,
    );

    return formatter.format(amount);
  }

  /// Format with compact notation (e.g., ₹1.2K, ₹3.5L)
  static String formatCompact(
    double amount, {
    String? currencyCode,
    String? locale,
  }) {
    final code = currencyCode ?? 'INR';
    final symbol = currencySymbols[code] ?? defaultSymbol;

    // Indian numbering system
    if (code == 'INR') {
      if (amount >= 10000000) {
        return '$symbol${(amount / 10000000).toStringAsFixed(1)}Cr';
      } else if (amount >= 100000) {
        return '$symbol${(amount / 100000).toStringAsFixed(1)}L';
      } else if (amount >= 1000) {
        return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
      }
    } else {
      // Western numbering
      if (amount >= 1000000000) {
        return '$symbol${(amount / 1000000000).toStringAsFixed(1)}B';
      } else if (amount >= 1000000) {
        return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
      } else if (amount >= 1000) {
        return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
      }
    }

    return format(amount, currencyCode: code, locale: locale);
  }

  /// Format savings with + prefix
  static String formatSavings(
    double amount, {
    String? currencyCode,
    String? locale,
  }) {
    final formatted = format(
      amount.abs(),
      currencyCode: currencyCode,
      locale: locale,
    );
    return amount >= 0 ? '+$formatted' : '-$formatted';
  }

  /// Format cost per km
  static String formatCostPerKm(
    double cost, {
    String? currencyCode,
    String? locale,
  }) {
    final formatted = format(
      cost,
      currencyCode: currencyCode,
      locale: locale,
      decimalDigits: 2,
    );
    return '$formatted/km';
  }

  /// Format cost per month
  static String formatMonthly(
    double cost, {
    String? currencyCode,
    String? locale,
  }) {
    final formatted = format(
      cost,
      currencyCode: currencyCode,
      locale: locale,
    );
    return '$formatted/month';
  }

  /// Format cost per year
  static String formatYearly(
    double cost, {
    String? currencyCode,
    String? locale,
  }) {
    final formatted = format(
      cost,
      currencyCode: currencyCode,
      locale: locale,
    );
    return '$formatted/year';
  }

  /// Parse currency string to double
  static double? parse(String value) {
    // Remove currency symbols and formatting
    final cleaned =
        value.replaceAll(RegExp(r'[^\d.,\-]'), '').replaceAll(',', '');
    return double.tryParse(cleaned);
  }

  /// Get currency symbol by code
  static String getSymbol(String currencyCode) {
    return currencySymbols[currencyCode.toUpperCase()] ?? defaultSymbol;
  }

  /// Get currency code by locale
  static String getCurrencyCode(String locale) {
    final currencyByLocale = {
      'en_IN': 'INR',
      'hi_IN': 'INR',
      'en_US': 'USD',
      'en_GB': 'GBP',
      'de_DE': 'EUR',
      'fr_FR': 'EUR',
      'ja_JP': 'JPY',
      'zh_CN': 'CNY',
      'ko_KR': 'KRW',
      'ru_RU': 'RUB',
      'pt_BR': 'BRL',
      // Add more as needed
    };
    return currencyByLocale[locale] ?? 'INR';
  }

  /// Format percentage
  static String formatPercentage(double value, {int decimalDigits = 1}) {
    return '${value.toStringAsFixed(decimalDigits)}%';
  }

  /// Format number with grouping (e.g., 1,234,567)
  static String formatNumber(double value, {String? locale}) {
    final formatter = NumberFormat.decimalPattern(locale ?? 'en_IN');
    return formatter.format(value);
  }
}

import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

class Formatters {
  Formatters._();

  // ───── Currency Formatting ─────

  /// Formats [amount] as currency using the given [currencyCode].
  /// Falls back to the default currency when the code is not recognised.
  static String currency(
    double amount, {
    String? currencyCode,
    bool showSign = false,
  }) {
    final code = currencyCode ?? AppConstants.defaultCurrencyCode;
    final symbol =
        AppConstants.currencySymbols[code] ?? AppConstants.defaultCurrencySymbol;

    final formatter = NumberFormat.currency(
      locale: 'es_MX',
      symbol: symbol,
      decimalDigits: AppConstants.decimalDigits,
    );

    final formatted = formatter.format(amount.abs());

    if (showSign && amount != 0) {
      return amount > 0 ? '+$formatted' : '-$formatted';
    }

    return amount < 0 ? '-$formatted' : formatted;
  }

  /// Compact currency format for large numbers (e.g. \$1.2K, \$3.4M).
  static String currencyCompact(
    double amount, {
    String? currencyCode,
  }) {
    final code = currencyCode ?? AppConstants.defaultCurrencyCode;
    final symbol =
        AppConstants.currencySymbols[code] ?? AppConstants.defaultCurrencySymbol;

    final formatter = NumberFormat.compactCurrency(
      locale: 'es_MX',
      symbol: symbol,
      decimalDigits: 1,
    );

    return formatter.format(amount);
  }

  /// Returns just the numeric portion, no currency symbol.
  static String number(double value, {int decimalDigits = 2}) {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: 'es_MX',
      decimalDigits: decimalDigits,
    );
    return formatter.format(value);
  }

  // ───── Date Formatting ─────

  /// Full date: "27 de marzo de 2026"
  static String dateFull(DateTime date) {
    return DateFormat("d 'de' MMMM 'de' yyyy", 'es_MX').format(date);
  }

  /// Short date: "27 mar 2026"
  static String dateShort(DateTime date) {
    return DateFormat('d MMM yyyy', 'es_MX').format(date);
  }

  /// Medium date: "27 de marzo"
  static String dateMedium(DateTime date) {
    return DateFormat("d 'de' MMMM", 'es_MX').format(date);
  }

  /// Numeric date: "27/03/2026"
  static String dateNumeric(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'es_MX').format(date);
  }

  /// Day and month: "27 mar"
  static String dateDayMonth(DateTime date) {
    return DateFormat('d MMM', 'es_MX').format(date);
  }

  /// Time only: "14:30"
  static String time(DateTime date) {
    return DateFormat('HH:mm', 'es_MX').format(date);
  }

  /// Date and time: "27 mar 2026, 14:30"
  static String dateTime(DateTime date) {
    return DateFormat('d MMM yyyy, HH:mm', 'es_MX').format(date);
  }

  /// Relative date label ("Hoy", "Ayer", or short date).
  static String dateRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Ayer';
    if (difference < 7) return DateFormat('EEEE', 'es_MX').format(date);
    return dateShort(date);
  }

  /// Month and year: "Marzo 2026"
  static String monthYear(DateTime date) {
    final formatted = DateFormat('MMMM yyyy', 'es_MX').format(date);
    // Capitalise the first letter
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  /// Month name only: "Marzo"
  static String monthName(int month) {
    final date = DateTime(2026, month);
    final name = DateFormat('MMMM', 'es_MX').format(date);
    return name[0].toUpperCase() + name.substring(1);
  }

  // ───── Percentage Formatting ─────

  /// Formats [value] as a percentage string: "75.5%"
  static String percentage(double value, {int decimalDigits = 1}) {
    return '${value.toStringAsFixed(decimalDigits)}%';
  }

  /// Formats a ratio (0.0 – 1.0) as a percentage: "75.5%"
  static String ratioToPercentage(double ratio, {int decimalDigits = 1}) {
    return percentage(ratio * 100, decimalDigits: decimalDigits);
  }

  // ───── Miscellaneous ─────

  /// Truncates [text] to [maxLength] and appends an ellipsis if needed.
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Capitalises the first letter of each word.
  static String capitalise(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}

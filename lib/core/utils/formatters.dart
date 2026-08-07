import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Formatting helpers for money, numbers and dates.
///
/// All currency formatting flows through [currencyFormatFor] so a user's
/// preferred currency code/locale can be injected from settings.
abstract final class Formatters {
  /// Builds an `NumberFormat.currency` for [currencyCode] and [locale].
  static NumberFormat currencyFormatFor({
    required String currencyCode,
    String? locale,
  }) {
    final NumberFormat format;
    try {
      format = NumberFormat.currency(
        locale: locale ?? _localeName(),
        symbol: _symbolFor(currencyCode),
      );
    } catch (_) {
      // Fall back gracefully if the locale is not registered.
      return NumberFormat.currency(
        locale: 'en',
        symbol: _symbolFor(currencyCode),
      );
    }
    return format;
  }

  /// Compact currency for chart axis labels, e.g. $1.2K.
  static NumberFormat compactCurrencyFor(String currencyCode) =>
      NumberFormat.compactCurrency(
        locale: 'en',
        symbol: _symbolFor(currencyCode),
        decimalDigits: 1,
      );

  /// Locale-aware currency symbol. Falls back to the ISO code.
  static String _symbolFor(String code) {
    if (code.isEmpty) return '';
    const known = <String, String>{
      'USD': r'$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'NGN': '₦',
      'GHS': 'GH₵',
      'KES': 'KSh',
      'TZS': 'TSh',
      'UGX': 'USh',
      'ZAR': 'R',
      'CNY': '¥',
      'INR': '₹',
      'CAD': r'$',
      'AUD': r'$',
      'CHF': 'CHF',
    };
    return known[code] ?? code;
  }

  static String _localeName() => Intl.getCurrentLocale();

  /// Formats [amount] as currency for [currencyCode].
  static String currency(double amount, String currencyCode, {String? locale}) {
    final format = currencyFormatFor(
      currencyCode: currencyCode,
      locale: locale,
    );
    return format.format(amount);
  }

  /// Formats [amount] as a signed currency for transaction lists.
  static String signedCurrency(
    double amount,
    String currencyCode, {
    String? locale,
  }) {
    final sign = amount >= 0 ? '+' : '−';
    return '$sign${currency(amount.abs(), currencyCode, locale: locale)}';
  }

  /// Compact number, e.g. 12500 -> "12.5K".
  static String compact(double value) =>
      NumberFormat.compact(locale: 'en').format(value);

  /// Large currency amount compacted, e.g. 12500 -> "$12.5K".
  static String compactCurrency(double amount, String currencyCode) =>
      compactCurrencyFor(currencyCode).format(amount);

  /// Date -> "Mon, Aug 3".
  static String mediumDate(DateTime date, {String? locale}) =>
      DateFormat.yMMMMEEEEd(locale ?? _localeName()).format(date);

  /// Date -> "Aug 3".
  static String shortDate(DateTime date, {String? locale}) =>
      DateFormat('MMM d', locale ?? _localeName()).format(date);

  /// Date -> "Aug 3, 2026".
  static String fullDate(DateTime date, {String? locale}) =>
      DateFormat.yMMMd(locale ?? _localeName()).format(date);

  /// Date -> "3 Aug 2026".
  static String fullDateReversed(DateTime date, {String? locale}) =>
      DateFormat('d MMM yyyy', locale ?? _localeName()).format(date);

  /// Time -> "09:30 AM".
  static String time(DateTime date, {String? locale}) =>
      DateFormat.jm(locale ?? _localeName()).format(date);

  /// Date + time.
  static String dateTime(DateTime date, {String? locale}) =>
      '${fullDate(date, locale: locale)} · ${time(date, locale: locale)}';

  /// Relative label for section headers: Today / Yesterday / Mon, Aug 3.
  static String relativeDay(DateTime date, {DateTime? now}) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final day = DateUtils.dateOnly(date);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return shortDate(date);
  }

  /// Weekday, e.g. "Monday".
  static String weekday(DateTime date, {String? locale}) =>
      DateFormat.EEEE(locale ?? _localeName()).format(date);

  /// Month + year, e.g. "August 2026".
  static String monthYear(DateTime date, {String? locale}) =>
      DateFormat.yMMMM(locale ?? _localeName()).format(date);

  /// Swahili short month + year, e.g. "Ago 2026". Hand-rolled rather than
  /// `DateFormat(locale: 'sw')` since `'sw'` isn't a registered app locale
  /// and intl would throw if its data was never initialized.
  static const _swahiliMonths = <String>[
    'Jan',
    'Feb',
    'Machi',
    'Aprili',
    'Mei',
    'Juni',
    'Julai',
    'Ago',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String swahiliMonthYear(DateTime date) =>
      '${_swahiliMonths[date.month - 1]} ${date.year}';

  static const _swahiliWeekdays = <String>[
    'Jumatatu',
    'Jumanne',
    'Jumatano',
    'Alhamisi',
    'Ijumaa',
    'Jumamosi',
    'Jumapili',
  ];

  static const _swahiliMonthsFull = <String>[
    'Januari',
    'Februari',
    'Machi',
    'Aprili',
    'Mei',
    'Juni',
    'Julai',
    'Agosti',
    'Septemba',
    'Oktoba',
    'Novemba',
    'Desemba',
  ];

  /// Swahili full date, e.g. "Jumatano, 5 Agosti 2026". Hand-rolled for the
  /// same reason as [swahiliMonthYear].
  static String swahiliFullDate(DateTime date) =>
      '${_swahiliWeekdays[date.weekday - 1]}, ${date.day} '
      '${_swahiliMonthsFull[date.month - 1]} ${date.year}';
}

import 'package:flutter/animation.dart';

/// Application-level constants that are not user-facing copy.
abstract final class AppConstants {
  // Layout
  static const double pagePadding = 20;
  static const double pageMaxWidth = 1200;
  static const double sectionGap = 24;

  // Motion
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration pageTransition = Duration(milliseconds: 320);

  // Curves
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;

  // Defaults
  static const String defaultCurrencyCode = 'USD';
  static const String defaultLocale = 'en';

  // Chart
  static const double chartAnimationDurationMs = 900;

  // Search / pagination
  static const int recentTransactionsLimit = 6;
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system.
///
/// Sora for display/headlines (premium-finance look), Manrope for body and
/// UI copy (high legibility). Built per-[BuildContext] so Google Fonts can
/// resolve the correct font files at runtime.
abstract final class AppTypography {
  static const double _display = 34;
  static const double _headline = 26;
  static const double _title = 20;
  static const double _body = 15;
  static const double _label = 13;

  /// Full [TextTheme] wired to the active [ColorScheme].
  static TextTheme textTheme(ColorScheme scheme) {
    final bodyBase = GoogleFonts.manropeTextTheme();
    final displayBase = GoogleFonts.soraTextTheme();

    final Color primaryText = scheme.onSurface;
    final Color secondaryText = scheme.onSurfaceVariant;

    return bodyBase.copyWith(
      displayLarge: displayBase.displayLarge?.copyWith(
        fontSize: _display + 22,
        height: 1.05,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: primaryText,
      ),
      displayMedium: displayBase.displayMedium?.copyWith(
        fontSize: _display + 12,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: primaryText,
      ),
      displaySmall: displayBase.displaySmall?.copyWith(
        fontSize: _display,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: primaryText,
      ),
      headlineLarge: displayBase.headlineLarge?.copyWith(
        fontSize: _headline + 6,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: primaryText,
      ),
      headlineMedium: displayBase.headlineMedium?.copyWith(
        fontSize: _headline,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      headlineSmall: displayBase.headlineSmall?.copyWith(
        fontSize: _headline - 2,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: primaryText,
      ),
      titleLarge: displayBase.titleLarge?.copyWith(
        fontSize: _title,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      titleMedium: bodyBase.titleMedium?.copyWith(
        fontSize: _title - 2,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      titleSmall: bodyBase.titleSmall?.copyWith(
        fontSize: _title - 4,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      bodyLarge: bodyBase.bodyLarge?.copyWith(
        fontSize: _body + 1,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryText,
      ),
      bodyMedium: bodyBase.bodyMedium?.copyWith(
        fontSize: _body,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryText,
      ),
      bodySmall: bodyBase.bodySmall?.copyWith(
        fontSize: _body - 2,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: secondaryText,
      ),
      labelLarge: bodyBase.labelLarge?.copyWith(
        fontSize: _label + 1,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      labelMedium: bodyBase.labelMedium?.copyWith(
        fontSize: _label,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: secondaryText,
      ),
      labelSmall: bodyBase.labelSmall?.copyWith(
        fontSize: _label - 2,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondaryText,
      ),
    );
  }

  /// Convenience for a single display-style [TextStyle].
  static TextStyle displayStyle(Color color, {double size = _display}) =>
      GoogleFonts.sora(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
        color: color,
      );

  /// Convenience for a single body-style [TextStyle].
  static TextStyle bodyStyle(Color color, {double size = _body}) =>
      GoogleFonts.manrope(
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );
}

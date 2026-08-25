import 'package:flutter/material.dart';

/// Central brand palette for Matumizi Leo.
///
/// Kept framework-agnostic: the [ColorScheme]s in [AppTheme] are built from
/// these tokens so light/dark variants stay consistent and testable.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFF4CAF50);
  static const Color accent = Color(0xFFFFC107);

  // Backgrounds
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF0E1512);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF161F1A);
  static const Color surfaceDarkElevated = Color(0xFF1E2A24);

  // Semantic
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFB8C00);
  static const Color info = Color(0xFF2196F3);

  // Text
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textPrimaryDark = Color(0xFFF1F5F3);
  static const Color textSecondaryDark = Color(0xFF94A3A0);

  // Outlines
  static const Color outlineLight = Color(0xFFE2E8F0);
  static const Color outlineDark = Color(0xFF2A3A32);

  // Neumorphism — the single flat tone every surface is "extruded" from, plus
  // the highlight/shadow pair used to fake convex (raised) and concave (inset)
  // depth via paired BoxShadows/gradients. See NeumorphicBox.
  static const Color neumorphicBaseLight = Color(0xFFE7ECF3);
  static const Color neumorphicLightShadowLight = Color(0xFFFFFFFF);
  static const Color neumorphicDarkShadowLight = Color(0xFFA9B4C4);

  static const Color neumorphicBaseDark = Color(0xFF161F1A);
  static const Color neumorphicLightShadowDark = Color(0xFF212D26);
  static const Color neumorphicDarkShadowDark = Color(0xFF0A100D);

  /// Assorted categorical colors for charts, wallets and categories.
  static const List<Color> chartPalette = <Color>[
    Color(0xFF2E7D32),
    Color(0xFF4CAF50),
    Color(0xFFFFC107),
    Color(0xFFE53935),
    Color(0xFF2196F3),
    Color(0xFF8E24AA),
    Color(0xFFFB8C00),
    Color(0xFF00897B),
    Color(0xFF5C6BC0),
    Color(0xFFD81B60),
  ];
}

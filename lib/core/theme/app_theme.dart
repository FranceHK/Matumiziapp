import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Builds the Material 3 [ThemeData] for Matumizi Leo.
///
/// Two static factories — [light] and [dark] — share the same component
/// styling while swapping the [ColorScheme]. Cards are rounded with soft
/// elevation shadows, inputs are filled & pill-shaped, and the app bar is
/// transparent for the modern "banking app" feel.
abstract final class AppTheme {
  static const double radius = 20;
  static const double radiusSmall = 14;
  static const double elevation = 2;

  static ThemeData light() => _build(_lightScheme(), Brightness.light);

  static ThemeData dark() => _build(_darkScheme(), Brightness.dark);

  // ---------------------------------------------------------------------------
  // Color schemes
  // ---------------------------------------------------------------------------

  // Neumorphism keeps every surface tier the same flat tone — depth comes
  // from NeumorphicBox's paired shadows, not from tinted elevation layers.
  static ColorScheme _lightScheme() => ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFB7DFBB),
    onPrimaryContainer: const Color(0xFF0C3A10),
    secondary: AppColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFCDE8CE),
    onSecondaryContainer: const Color(0xFF123D17),
    tertiary: AppColors.accent,
    onTertiary: const Color(0xFF1A1200),
    tertiaryContainer: const Color(0xFFFFE08A),
    onTertiaryContainer: const Color(0xFF2A2200),
    error: AppColors.error,
    onError: Colors.white,
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF410002),
    surface: AppColors.neumorphicBaseLight,
    onSurface: AppColors.textPrimaryLight,
    surfaceContainerLowest: AppColors.neumorphicBaseLight,
    surfaceContainerLow: AppColors.neumorphicBaseLight,
    surfaceContainer: AppColors.neumorphicBaseLight,
    surfaceContainerHighest: AppColors.neumorphicBaseLight,
    onSurfaceVariant: AppColors.textSecondaryLight,
    outline: AppColors.neumorphicDarkShadowLight.withValues(alpha: 0.6),
    outlineVariant: AppColors.neumorphicDarkShadowLight.withValues(alpha: 0.35),
    shadow: AppColors.neumorphicDarkShadowLight,
    surfaceTint: Colors.transparent,
    inverseSurface: const Color(0xFF1A2320),
    onInverseSurface: Colors.white,
  );

  static ColorScheme _darkScheme() => ColorScheme.dark(
    primary: const Color(0xFF81C784),
    onPrimary: const Color(0xFF0C3A10),
    primaryContainer: const Color(0xFF1D4A20),
    onPrimaryContainer: const Color(0xFFB7DFBB),
    secondary: const Color(0xFFA5D6A7),
    onSecondary: const Color(0xFF123D17),
    secondaryContainer: const Color(0xFF1B5E20),
    onSecondaryContainer: const Color(0xFFCDE8CE),
    tertiary: const Color(0xFFFFD54F),
    onTertiary: const Color(0xFF1A1200),
    tertiaryContainer: const Color(0xFF4A3D00),
    onTertiaryContainer: const Color(0xFFFFE08A),
    error: const Color(0xFFFF8A80),
    onError: const Color(0xFF410002),
    errorContainer: const Color(0xFF6E1B14),
    onErrorContainer: const Color(0xFFFFDAD6),
    surface: AppColors.neumorphicBaseDark,
    onSurface: AppColors.textPrimaryDark,
    surfaceContainerLowest: AppColors.neumorphicBaseDark,
    surfaceContainerLow: AppColors.neumorphicBaseDark,
    surfaceContainer: AppColors.neumorphicBaseDark,
    surfaceContainerHighest: AppColors.neumorphicBaseDark,
    onSurfaceVariant: AppColors.textSecondaryDark,
    outline: AppColors.neumorphicDarkShadowDark.withValues(alpha: 0.8),
    outlineVariant: AppColors.neumorphicDarkShadowDark.withValues(alpha: 0.5),
    shadow: AppColors.neumorphicDarkShadowDark,
    surfaceTint: Colors.transparent,
    inverseSurface: AppColors.textPrimaryDark,
    onInverseSurface: AppColors.backgroundDark,
  );

  // ---------------------------------------------------------------------------
  // ThemeData assembly
  // ---------------------------------------------------------------------------

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final textTheme = AppTypography.textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      textTheme: textTheme,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,

      // Cards — the real neumorphic look comes from AppCard/NeumorphicBox;
      // this is just a flat fallback for any stray stock Card.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        color: scheme.surfaceContainerLow,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),

      // Buttons.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          disabledForegroundColor: scheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Inputs — flat & borderless by default (fields that want the full
      // engraved look wrap themselves in NeumorphicBox(style: inset), e.g.
      // AmountField/SearchField); a colored ring still marks focus/error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),

      // App bar — transparent, centered-ish title.
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface),
        systemOverlayStyle: brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),

      // Chips — pill shaped, flat (no border — neumorphic surfaces read via
      // shadow, not outline).
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(side: BorderSide.none),
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primary,
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide.none,
        showCheckmark: false,
      ),

      // Bottom navigation is a fully custom NeumorphicBox-based bar — see
      // RootShell — so no NavigationBarThemeData here.

      // Dialogs, sheets, lists.
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        showDragHandle: true,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
        iconColor: scheme.primary,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        subtitleTextStyle: textTheme.bodySmall,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.inverseSurface,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        inactiveTrackColor: scheme.surfaceContainerHighest,
        trackHeight: 4,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
      ),
    );
  }
}

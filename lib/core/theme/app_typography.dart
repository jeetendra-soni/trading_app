import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/core/theme/app_colors.dart';

/// Configuration state for app theme typography (font family and font size scale).
class ThemeSettings {
  final String? fontFamily;
  final double fontSizeScale;

  const ThemeSettings({
    this.fontFamily,
    this.fontSizeScale = 1.0,
  });

  ThemeSettings copyWith({
    String? fontFamily,
    double? fontSizeScale,
  }) {
    return ThemeSettings(
      fontFamily: fontFamily ?? this.fontFamily,
      fontSizeScale: fontSizeScale ?? this.fontSizeScale,
    );
  }
}

/// State notifier to update global font family and font size dynamically.
class ThemeSettingsNotifier extends StateNotifier<ThemeSettings> {
  ThemeSettingsNotifier() : super(const ThemeSettings());

  /// Sets global font family across the app.
  void setFontFamily(String? fontFamily) {
    state = state.copyWith(fontFamily: fontFamily);
  }

  /// Sets global font size scaling factor (e.g., 0.85 for small, 1.0 for normal, 1.15 for large).
  void setFontSizeScale(double scale) {
    state = state.copyWith(fontSizeScale: scale.clamp(0.7, 1.5));
  }

  /// Resets typography settings to default.
  void reset() {
    state = const ThemeSettings();
  }
}

/// Provider for dynamic global theme settings (font family & font size scale).
final themeSettingsProvider =
    StateNotifierProvider<ThemeSettingsNotifier, ThemeSettings>((ref) {
  return ThemeSettingsNotifier();
});

/// Centralized global typography configuration for font family, font size,
/// font weights, and Flutter TextTheme management.
class AppTypography {
  AppTypography._();

  /// Default global font family name.
  /// Set this to a custom font family string (e.g., 'Inter', 'Roboto') or null for system default.
  static String? fontFamily;

  /// Global font size scaling factor applied to all text styles.
  static double fontSizeFactor = 1.0;

  // Base Font Sizes
  static const double displayLargeSize = 32.0;
  static const double displayMediumSize = 28.0;
  static const double displaySmallSize = 24.0;

  static const double headlineLargeSize = 22.0;
  static const double headlineMediumSize = 18.0;
  static const double headlineSmallSize = 16.0;

  static const double titleLargeSize = 18.0;
  static const double titleMediumSize = 16.0;
  static const double titleSmallSize = 14.0;

  static const double bodyLargeSize = 16.0;
  static const double bodyMediumSize = 14.0;
  static const double bodySmallSize = 12.0;

  static const double labelLargeSize = 14.0;
  static const double labelMediumSize = 12.0;
  static const double labelSmallSize = 10.0;

  // Font Weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Creates a unified [TextTheme] for the application, applying the font family,
  /// font size scale factor, and text colors.
  static TextTheme createTextTheme({
    String? family,
    double scale = 1.0,
    Color textPrimary = AppColors.textPrimary,
    Color textSecondary = AppColors.textSecondary,
    Color textMuted = AppColors.textMuted,
  }) {
    final activeFamily = family ?? fontFamily;
    final activeScale = scale * fontSizeFactor;

    TextStyle buildStyle({
      required double size,
      required FontWeight weight,
      required Color color,
      double? letterSpacing,
      double? height,
    }) {
      return TextStyle(
        fontFamily: activeFamily,
        fontSize: size * activeScale,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }

    return TextTheme(
      displayLarge: buildStyle(
        size: displayLargeSize,
        weight: bold,
        color: textPrimary,
      ),
      displayMedium: buildStyle(
        size: displayMediumSize,
        weight: bold,
        color: textPrimary,
      ),
      displaySmall: buildStyle(
        size: displaySmallSize,
        weight: bold,
        color: textPrimary,
      ),
      headlineLarge: buildStyle(
        size: headlineLargeSize,
        weight: bold,
        color: textPrimary,
      ),
      headlineMedium: buildStyle(
        size: headlineMediumSize,
        weight: semiBold,
        color: textPrimary,
      ),
      headlineSmall: buildStyle(
        size: headlineSmallSize,
        weight: semiBold,
        color: textPrimary,
      ),
      titleLarge: buildStyle(
        size: titleLargeSize,
        weight: bold,
        color: textPrimary,
      ),
      titleMedium: buildStyle(
        size: titleMediumSize,
        weight: semiBold,
        color: textPrimary,
      ),
      titleSmall: buildStyle(
        size: titleSmallSize,
        weight: medium,
        color: textPrimary,
      ),
      bodyLarge: buildStyle(
        size: bodyLargeSize,
        weight: regular,
        color: textPrimary,
      ),
      bodyMedium: buildStyle(
        size: bodyMediumSize,
        weight: regular,
        color: textSecondary,
      ),
      bodySmall: buildStyle(
        size: bodySmallSize,
        weight: regular,
        color: textMuted,
      ),
      labelLarge: buildStyle(
        size: labelLargeSize,
        weight: semiBold,
        color: textPrimary,
      ),
      labelMedium: buildStyle(
        size: labelMediumSize,
        weight: medium,
        color: textSecondary,
      ),
      labelSmall: buildStyle(
        size: labelSmallSize,
        weight: medium,
        color: textMuted,
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../widgets/app_ui.dart';

class AppThemePreset {
  final String id;
  final Color primary;
  final Color primaryLight;
  final Color background;
  final Color surface;
  final Color darkBackground;
  final Color darkSurface;
  final LinearGradient headerGradient;
  final LinearGradient balanceGradient;

  const AppThemePreset({
    required this.id,
    required this.primary,
    required this.primaryLight,
    required this.background,
    required this.surface,
    required this.darkBackground,
    required this.darkSurface,
    required this.headerGradient,
    required this.balanceGradient,
  });

  ThemeData lightTheme() => _buildTheme(
        brightness: Brightness.light,
        scaffold: background,
        surfaceColor: surface,
        onSurface: AppColors.onSurface,
      );

  ThemeData darkTheme() => _buildTheme(
        brightness: Brightness.dark,
        scaffold: darkBackground,
        surfaceColor: darkSurface,
        onSurface: const Color(0xFFF1F5F9),
      );

  ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffold,
    required Color surfaceColor,
    required Color onSurface,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: primaryLight,
              secondary: primary,
              tertiary: AppColors.accent,
              surface: surfaceColor,
              onSurface: onSurface,
              onPrimary: AppColors.onPrimary,
            )
          : ColorScheme.light(
              primary: primary,
              secondary: primaryLight,
              tertiary: AppColors.accent,
              surface: surfaceColor,
              onPrimary: Colors.white,
              onSurface: onSurface,
            ),
      textTheme: AppTypography.textTheme(brightness),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTypography.titleLarge(color: onSurface),
        iconTheme: IconThemeData(color: onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.fabBg,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkSurface : AppColors.surfaceVariant,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: primary.withValues(alpha: 0.15)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.iconOnPastel,
        textColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        subtitleTextStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
      ),
    );
  }
}

class AppThemePresets {
  AppThemePresets._();

  static const AppThemePreset defaultPreset = AppThemePreset(
    id: 'theme_default',
    primary: AppColors.primary,
    primaryLight: AppColors.cardBlue,
    background: AppColors.background,
    surface: AppColors.surface,
    darkBackground: AppColors.darkBackground,
    darkSurface: AppColors.darkCard,
    headerGradient: AppColors.headerGradient,
    balanceGradient: AppColors.heroGradient,
  );

  static const AppThemePreset ocean = AppThemePreset(
    id: 'theme_ocean',
    primary: Color(0xFF0288D1),
    primaryLight: Color(0xFF4FC3F7),
    background: Color(0xFFF0F8FF),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF0D2137),
    darkSurface: Color(0xFF1A3350),
    headerGradient: LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)]),
    balanceGradient: LinearGradient(colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)]),
  );

  static const AppThemePreset forest = AppThemePreset(
    id: 'theme_forest',
    primary: Color(0xFF43A047),
    primaryLight: Color(0xFF81C784),
    background: Color(0xFFF5FFF5),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF0F2A15),
    darkSurface: Color(0xFF1A3D22),
    headerGradient: LinearGradient(colors: [Color(0xFFE8F5E9), Color(0xFF81C784)]),
    balanceGradient: LinearGradient(colors: [Color(0xFF81C784), Color(0xFF43A047)]),
  );

  static const AppThemePreset sunset = AppThemePreset(
    id: 'theme_sunset',
    primary: Color(0xFFFF7043),
    primaryLight: Color(0xFFFFAB91),
    background: Color(0xFFFFF9F0),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF2A1F0F),
    darkSurface: Color(0xFF3D2E18),
    headerGradient: LinearGradient(colors: [Color(0xFFFFE0B2), Color(0xFFFFAB91)]),
    balanceGradient: LinearGradient(colors: [Color(0xFFFFAB91), Color(0xFFFF7043)]),
  );

  static const AppThemePreset lavender = AppThemePreset(
    id: 'theme_lavender',
    primary: Color(0xFFB39DDB),
    primaryLight: Color(0xFFD1C4E9),
    background: Color(0xFFF8F5FF),
    surface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF1E1033),
    darkSurface: Color(0xFF2E1A47),
    headerGradient: LinearGradient(colors: [Color(0xFFD1C4E9), Color(0xFFB39DDB)]),
    balanceGradient: LinearGradient(colors: [Color(0xFFB39DDB), Color(0xFF9575CD)]),
  );

  static const Map<String, AppThemePreset> byId = {
    'theme_default': defaultPreset,
    'theme_ocean': ocean,
    'theme_forest': forest,
    'theme_sunset': sunset,
    'theme_lavender': lavender,
  };

  static AppThemePreset get(String? id) => byId[id] ?? defaultPreset;
}

class AppBackground {
  final String id;
  final LinearGradient gradient;

  const AppBackground({required this.id, required this.gradient});

  static const AppBackground defaultBg = AppBackground(
    id: 'bg_default',
    gradient: AppColors.heroGradient,
  );

  static const AppBackground study = AppBackground(
    id: 'bg_study',
    gradient: LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFFE0F2F1), Color(0xFFFFF9C4)]),
  );

  static const AppBackground stars = AppBackground(
    id: 'bg_stars',
    gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF4338CA), Color(0xFF818CF8)]),
  );

  static const AppBackground pastelGradient = AppBackground(
    id: 'bg_gradient',
    gradient: LinearGradient(colors: [Color(0xFFE3F2FD), Color(0xFFFFF9C4), Color(0xFFFCE4EC), Color(0xFFE0F2F1)]),
  );

  static const AppBackground minimal = AppBackground(
    id: 'bg_minimal',
    gradient: LinearGradient(colors: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)]),
  );

  static const Map<String, AppBackground> byId = {
    'bg_default': defaultBg,
    'bg_study': study,
    'bg_stars': stars,
    'bg_gradient': pastelGradient,
    'bg_minimal': minimal,
  };

  static AppBackground get(String? id) => byId[id] ?? defaultBg;
}

class CardStyle {
  final String id;
  final double borderRadius;
  final double borderWidth;
  final Color borderColor;
  final Color accentColor;
  final bool glassEffect;

  const CardStyle({
    required this.id,
    this.borderRadius = 20,
    this.borderWidth = 0,
    this.borderColor = Colors.transparent,
    this.accentColor = AppColors.primary,
    this.glassEffect = false,
  });

  static const CardStyle defaultStyle = CardStyle(id: 'skin_default');

  static const CardStyle rounded = CardStyle(
    id: 'skin_rounded',
    borderRadius: 28,
    accentColor: AppColors.primaryLight,
  );

  static const CardStyle bold = CardStyle(
    id: 'skin_bold',
    borderRadius: 12,
    borderWidth: 2,
    borderColor: AppColors.primary,
    accentColor: AppColors.primaryDark,
  );

  static const CardStyle glass = CardStyle(
    id: 'skin_glass',
    borderRadius: 20,
    borderWidth: 1,
    borderColor: Color(0x33FFFFFF),
    accentColor: AppColors.primaryLight,
    glassEffect: true,
  );

  static const Map<String, CardStyle> byId = {
    'skin_default': defaultStyle,
    'skin_rounded': rounded,
    'skin_bold': bold,
    'skin_glass': glass,
  };

  static CardStyle get(String? id) => byId[id] ?? defaultStyle;
}

import 'package:flutter/material.dart';

/// Pastel palette matched to the Study Planner reference mockup.
/// Soft, milky tones — avoid saturated Material colors.
class AppColors {
  // ── Card pastels (mockup exact) ──
  static const Color cardBlue = Color(0xFFC2E7EB);
  static const Color cardGreen = Color(0xFFD4EDDA);
  static const Color cardYellow = Color(0xFFFFF2AF);
  static const Color cardPurple = Color(0xFFE8DFF5);
  static const Color cardPink = Color(0xFFFCE4EC);

  // Aliases used across screens
  static const Color pastelBlue = cardBlue;
  static const Color pastelMint = cardGreen;
  static const Color pastelYellow = cardYellow;
  static const Color pastelPink = cardPink;

  // ── Accent & primary (soft, not neon) ──
  static const Color accent = cardYellow;
  static const Color accentDark = Color(0xFFF5E6A3);
  static const Color primary = Color(0xFF7EB8C4);
  static const Color primaryLight = cardBlue;
  static const Color primaryDark = Color(0xFF5A9AAA);
  static const Color iconTint = Color(0xFF4A8FA0);
  static const Color iconOnPastel = Color(0xFF2E6B7A);

  // ── Text ──
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textMuted = Color(0xFF9E9E9E);

  // ── Surfaces ──
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color divider = Color(0xFFEEEEEE);

  static const Color onPrimary = textPrimary;
  static const Color onSurface = textPrimary;
  static const Color onSurfaceVariant = textSecondary;
  static const Color fabBg = Color(0xFF1A1A1A);

  static const Color success = Color(0xFF81C784);
  static const Color warning = Color(0xFFFFCC80);
  static const Color error = Color(0xFFE57373);
  static const Color coin = Color(0xFFFFD54F);

  // ── Dark mode (unchanged structure) ──
  static const Color darkBackground = Color(0xFF1A1A2E);
  static const Color darkSurface = Color(0xFF252542);
  static const Color darkCard = Color(0xFF2D2D4A);
  static const Color trueBlack = Color(0xFF1A1A1A);
  static const Color magenta = cardPink;
  static const Color magentaSoft = Color(0xFFF8BBD0);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBlue, Color(0xFFB8DFE5)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBlue, cardGreen],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardYellow, accentDark],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBlue, cardGreen, cardYellow],
  );

  /// Schedule block colors matching mockup order.
  static const List<Color> scheduleColors = [
    cardBlue,
    cardGreen,
    cardYellow,
    cardPurple,
    cardPink,
    Color(0xFFFFCCBC),
    Color(0xFFE1F5FE),
    Color(0xFFF3E5F5),
  ];

  static Color scheduleColor(int index) => scheduleColors[index % scheduleColors.length];
}

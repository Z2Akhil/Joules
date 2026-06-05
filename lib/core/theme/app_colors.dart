import 'package:flutter/material.dart';

class AppColors {
  // Light theme
  static const Color lightBackground = Color(0xFFE4EAF0);
  static const Color lightSurface = Color(0xFFEEF2F7);
  static const Color lightShadowDark = Color(0xFFA8B8CC);
  static const Color lightShadowLight = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF2D3142);
  static const Color lightTextSecondary = Color(0xFF7B8299);

  // Dark theme
  static const Color darkBackground = Color(0xFF1A1D27);
  static const Color darkSurface = Color(0xFF222636);
  static const Color darkShadowDark = Color(0xFF0F1119);
  static const Color darkShadowLight = Color(0xFF252A3A);
  static const Color darkText = Color(0xFFE8EDF5);
  static const Color darkTextSecondary = Color(0xFF8892AA);

  // Accent
  static const Color accent = Color(0xFFFF6B2B);
  static const Color accentLight = Color(0xFFFF9A5A);
  static const Color accentPink = Color(0xFFFF3B00);
  static const Color accentCyan = Color(0xFFFFB300);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Gradient
  static const List<Color> accentGradient = [accent, accentPink];
  static const List<Color> playerGradientDark = [
    Color(0xFF1A1D27),
    Color(0xFF2D1200),
    Color(0xFF1A1D27),
  ];
}

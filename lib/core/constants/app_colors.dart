import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Dark Theme Palette
  static const Color background = Color(0xFF0C0C14);
  static const Color surface = Color(0xFF141424);
  static const Color surfaceLight = Color(0xFF1E1E36);
  static const Color cardBg = Color(0xFF19192C);

  // Brand Accent Colors
  static const Color primary = Color(0xFF7C4DFF); // Vibrant Violet
  static const Color primaryLight = Color(0xFF9E77FF);
  static const Color primaryDark = Color(0xFF5A25D9);
  
  static const Color secondary = Color(0xFF00E5FF); // Electric Cyan (Sync)
  static const Color secondaryDark = Color(0xFF00B2CC);

  static const Color accent = Color(0xFFFF2A85); // Neon Pink (Live status)

  // Status & Badges
  static const Color online = Color(0xFF00E676);
  static const Color offline = Color(0xFF757575);
  static const Color synced = Color(0xFF00E5FF);
  static const Color reconnecting = Color(0xFFFFAB00);

  // Neutral Colors
  static const Color textPrimary = Color(0xFFF1F1F7);
  static const Color textSecondary = Color(0xFF9D9DB9);
  static const Color textMuted = Color(0xFF616180);
  static const Color border = Color(0xFF282846);

  // Gradient Definitions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E36), Color(0xFF141424)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

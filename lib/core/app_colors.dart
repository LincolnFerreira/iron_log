import 'package:flutter/material.dart';

class AppColors {
  // ========== Cores Base ==========
  // Azul (Escala completa - 15 tons)
  static const blue10 = Color(0xFFE6EDFF);
  static const blue20 = Color(0xFFCCDBFF);
  static const blue30 = Color(0xFFB3C9FF);
  static const blue40 = Color(0xFF99B7FF);
  static const blue50 = Color(0xFF80A5FF);
  static const blue60 = Color(0xFF6693FF);
  static const blue70 = Color(0xFF4D81FF);
  static const blue80 = Color(0xFF336FFF);
  static const blue90 = Color(0xFF1A5DFF);
  static const blue100 = Color(0xFF2E5BFF); // Base
  static const blue110 = Color(0xFF2951E6);
  static const blue120 = Color(0xFF2547CC);
  static const blue130 = Color(0xFF203DB3);
  static const blue140 = Color(0xFF1C3399);
  static const blue150 = Color(0xFF172980);

  // ========== Shades para primaryDark (blue40) ==========
  static const primaryDarkShade200 = blue20;
  static const primaryDarkShade600 = blue60;
  static const primaryDarkShade800 = blue100;

  // Neutros Light
  static const white = Color(0xFFFFFFFF);
  static const gray10 = Color(0xFFF5F7FA);
  static const gray20 = Color(0xFFE6EAEF);
  static const gray30 = Color(0xFFD3D9E0);
  static const gray40 = Color(0xFFC1C9D2);
  static const gray50 = Color(0xFF8A96B3);
  static const gray60 = Color(0xFF6E7B9B);
  static const gray70 = Color(0xFF4D5B7C);
  static const gray80 = Color(0xFF2D3A5C);
  static const gray90 = Color(0xFF1B243D);
  static const gray100 = Color(0xFF09122E);

  // Neutros Dark
  static const dark5 = Color(0xFF1F1F1F);
  static const dark10 = Color(0xFF121212);
  static const dark20 = Color(0xFF1E1E1E);
  static const dark30 = Color(0xFF2A2A2A);
  static const dark40 = Color(0xFF363636);
  static const dark50 = Color(0xFF424242);

  // Cores Semânticas (Ambos temas)
  static const success = Color(0xFF06C270);
  static const error = Color(0xFFFF3B3B);
  static const warning = Color(0xFFFFCC00);
  static const info = Color(0xFF0063F7);

  // ========== Cores Temáticas ==========
  // Light Theme
  static const primaryLight = Color(0xFF2E5BFF);
  static const backgroundLight = gray10;
  static const surfaceLight = white;
  static const textPrimaryLight = gray100;
  /// gray70 sobre gray10 ≈ 6,3:1 (WCAG AA para texto normal).
  static const textSecondaryLight = gray70;

  // Dark Theme
  static const primaryDark = Color(0xFF99B7FF);
  static const backgroundDark = dark10;
  // Prefer a slightly lighter surface than dark20 for better contrast over
  // backgroundDark. Use dark30 to mirror the light theme's card>background
  // separation (white over gray10).
  static const surfaceDark = dark30;
  static const textPrimaryDark = white;
  static const textSecondaryDark = gray50;
}

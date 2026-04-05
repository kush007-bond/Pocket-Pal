import 'package:flutter/material.dart';

/// Swiss Minimalist color palette.
/// High contrast, pure black/white with Klein Blue accent.
class AppColors {
  AppColors._();

  // Primary - International Klein Blue
  static const Color primary = Color(0xFF0055FF);
  static const Color primaryDark = Color(0xFF3388FF);
  static const Color primaryLight = Color(0xFF0055FF);

  // Secondary - minimal accent
  static const Color secondary = Color(0xFF0055FF);
  static const Color secondaryDark = Color(0xFF3388FF);
  static const Color secondaryLight = Color(0xFF0055FF);

  // Semantic colors - high contrast
  static const Color success = Color(0xFF000000);
  static const Color warning = Color(0xFFCC7700);
  static const Color error = Color(0xFFCC0000);
  static const Color info = Color(0xFF0055FF);

  // Light theme - Pure white base
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFF5F5F5);
  static const Color dividerLight = Color(0xFFDDDDDD);
  static const Color textPrimaryLight = Color(0xFF000000);
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color textTertiaryLight = Color(0xFF999999);

  // Dark theme - Pure black base
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF000000);
  static const Color cardDark = Color(0xFF111111);
  static const Color dividerDark = Color(0xFF333333);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFAAAAAA);
  static const Color textTertiaryDark = Color(0xFF666666);

  // Model type colors - kept for functionality
  static const Color modelLlm = Color(0xFF0055FF);
  static const Color modelVision = Color(0xFF0055FF);
  static const Color modelMultimodal = Color(0xFF0055FF);
  static const Color modelEmbedding = Color(0xFF0055FF);

  // Status colors
  static const Color downloading = Color(0xFF0055FF);
  static const Color downloaded = Color(0xFF000000);
  static const Color failed = Color(0xFFCC0000);
}

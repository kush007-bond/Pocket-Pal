import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App text styles.
class AppTextStyles {
  AppTextStyles._();

  // Display styles
  static TextStyle displayLarge(BuildContext context) =>
      Theme.of(context).textTheme.displayLarge!;

  static TextStyle displayMedium(BuildContext context) =>
      Theme.of(context).textTheme.displayMedium!;

  static TextStyle displaySmall(BuildContext context) =>
      Theme.of(context).textTheme.displaySmall!;

  // Headline styles
  static TextStyle headlineLarge(BuildContext context) =>
      Theme.of(context).textTheme.headlineLarge!;

  static TextStyle headlineMedium(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!;

  static TextStyle headlineSmall(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!;

  // Title styles
  static TextStyle titleLarge(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!;

  static TextStyle titleMedium(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!;

  static TextStyle titleSmall(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall!;

  // Body styles
  static TextStyle bodyLarge(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge!;

  static TextStyle bodyMedium(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!;

  static TextStyle bodySmall(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!;

  // Label styles
  static TextStyle labelLarge(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!;

  static TextStyle labelMedium(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium!;

  static TextStyle labelSmall(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall!;

  // Custom styles
  static TextStyle code(BuildContext context) =>
      GoogleFonts.firaCode(textStyle: Theme.of(context).textTheme.bodyMedium);

  static TextStyle chatMessage(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.5);
}

/// Create the base text theme.
TextTheme createTextTheme({bool isDark = false}) {
  final baseTextTheme = ThemeData(
    brightness: isDark ? Brightness.dark : Brightness.light,
  ).textTheme;

  return GoogleFonts.interTextTheme(baseTextTheme);
}

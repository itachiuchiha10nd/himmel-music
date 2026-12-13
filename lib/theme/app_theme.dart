import 'package:flutter/material.dart';

class HimmelColors {
static const midnight = Color(0xFF071426);
static const navy = Color(0xFF0B1930);
static const blue = Color(0xFF4DA9FF);
static const cyan = Color(0xFF9BE7FF);
static const gold = Color(0xFFD9B66F);
static const white = Color(0xFFFFFFFF);
static const muted = Color(0xFF91A5BF);
static const card = Color(0xFF122641);
static const border = Color(0xFF24466B);
}

class AppTheme {
static ThemeData get darkTheme {
return ThemeData(
useMaterial3: true,
brightness: Brightness.dark,
scaffoldBackgroundColor: HimmelColors.midnight,

  colorScheme: const ColorScheme.dark(
    primary: HimmelColors.blue,
    secondary: HimmelColors.gold,
    surface: HimmelColors.navy,
    onPrimary: HimmelColors.white,
    onSecondary: HimmelColors.midnight,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: HimmelColors.midnight,
    foregroundColor: HimmelColors.white,
    elevation: 0,
    centerTitle: false,
  ),

  cardTheme: CardThemeData(
    color: HimmelColors.card,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(
        color: HimmelColors.border,
        width: 0.5,
      ),
    ),
  ),

  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: HimmelColors.navy,
    indicatorColor: HimmelColors.blue.withValues(alpha: 0.2),
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: HimmelColors.card,
    hintStyle: const TextStyle(
      color: HimmelColors.muted,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(
        color: HimmelColors.border,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(
        color: HimmelColors.blue,
        width: 1.5,
      ),
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: HimmelColors.gold,
      foregroundColor: HimmelColors.midnight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 14,
      ),
    ),
  ),

  iconTheme: const IconThemeData(
    color: HimmelColors.cyan,
  ),

  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: HimmelColors.white,
    ),
    headlineMedium: TextStyle(
      fontSize: 25,
      fontWeight: FontWeight.bold,
      color: HimmelColors.white,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: HimmelColors.white,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      color: HimmelColors.muted,
    ),
  ),
);

}
}

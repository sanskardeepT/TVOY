import 'package:flutter/material.dart';

abstract final class TVOYColors {
  static const night = Color(0xFF101711);
  static const pine = Color(0xFF1B2A20);
  static const moss = Color(0xFF263A2C);
  static const gold = Color(0xFFE3E96A);
  static const sand = Color(0xFFD8C6A5);
  static const paper = Color(0xFFF4F0E3);
  static const ink = Color(0xFF1B241D);
  static const mist = Color(0xFFD1D7C8);
  static const calm = Color(0xFF9AAC8F);
  static const deep = Color(0xFFC0C99A);
  static const ember = Color(0xFFB66C52);
  static const wine = Color(0xFF49352D);
  static const muted = Color(0xFFA5AE9C);
}

ThemeData buildTVOYTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final colorScheme = base.colorScheme.copyWith(
    primary: TVOYColors.gold,
    onPrimary: TVOYColors.night,
    secondary: TVOYColors.sand,
    onSecondary: TVOYColors.ink,
    surface: TVOYColors.pine,
    onSurface: TVOYColors.paper,
    error: const Color(0xFFFF8F9B),
    onError: TVOYColors.night,
  );

  return base.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: TVOYColors.night,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: TVOYColors.paper,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 12,
    ),
    textTheme: base.textTheme
        .apply(bodyColor: TVOYColors.paper, displayColor: TVOYColors.paper)
        .copyWith(
          headlineMedium: const TextStyle(
            color: TVOYColors.paper,
            fontFamily: 'serif',
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w500,
          ),
          titleLarge: const TextStyle(
            color: TVOYColors.paper,
            fontFamily: 'serif',
            fontSize: 23,
            height: 1.2,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: const TextStyle(color: TVOYColors.mist, height: 1.5),
          labelSmall: const TextStyle(
            color: TVOYColors.muted,
            letterSpacing: 1.1,
            fontSize: 11,
          ),
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.055),
      hintStyle: const TextStyle(color: TVOYColors.muted),
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.11)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.11)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: TVOYColors.gold, width: 1.4),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TVOYColors.gold,
        foregroundColor: TVOYColors.night,
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TVOYColors.paper,
        minimumSize: const Size(48, 50),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: TVOYColors.night,
      indicatorColor: Color(0x332E2448),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, color: TVOYColors.mist),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? TVOYColors.gold
            : TVOYColors.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? TVOYColors.gold.withValues(alpha: 0.28)
            : Colors.white.withValues(alpha: 0.12),
      ),
    ),
  );
}

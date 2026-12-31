
import 'package:flutter/material.dart';

class AppTheme {
  static const Color blue = Color(0xFF62A8FF);
  static const Color deepBlue = Color(0xFF071426);

  static ThemeData dark({Color accent = blue}) => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: deepBlue,
    colorScheme: ColorScheme.dark(
      primary: accent,
      secondary: accent.withValues(alpha: .72),
      surface: const Color(0xFF12243A),
    ),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: .07),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.white.withValues(alpha: .10))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.white.withValues(alpha: .10))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: accent)),
    ),
  );

  static ThemeData light({Color accent = blue}) => ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.light),
  );
}

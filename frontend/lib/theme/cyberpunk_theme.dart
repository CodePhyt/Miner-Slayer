import 'package:flutter/material.dart';

// Cyberpunk color palette
const Color cyberpunkDark = Color(0xFF0D0D0D);
const Color cyberpunkDarker = Color(0xFF050505);
const Color cyberpunkGreen = Color(0xFF00FF41);
const Color cyberpunkCyan = Color(0xFF00D9FF);
const Color cyberpunkPurple = Color(0xFFB026FF);
const Color cyberpunkPink = Color(0xFFFF006E);
const Color cyberpunkYellow = Color(0xFFFFD60A);
const Color cyberpunkOrange = Color(0xFFFF6B00);
const Color cyberpunkGray = Color(0xFF1A1A1A);
const Color cyberpunkLightGray = Color(0xFF2A2A2A);

final ThemeData cyberpunkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: cyberpunkDarker,
  colorScheme: const ColorScheme.dark(
    primary: cyberpunkGreen,
    secondary: cyberpunkCyan,
    tertiary: cyberpunkPurple,
    surface: cyberpunkGray,
    background: cyberpunkDarker,
    error: cyberpunkPink,
    onPrimary: cyberpunkDark,
    onSecondary: cyberpunkDark,
    onSurface: Colors.white,
    onBackground: Colors.white,
    onError: Colors.white,
  ),
  cardTheme: CardTheme(
    color: cyberpunkGray,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: cyberpunkGreen, width: 1),
    ),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      color: cyberpunkGreen,
      fontSize: 32,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.2,
    ),
    displayMedium: TextStyle(
      color: cyberpunkCyan,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.0,
    ),
    titleLarge: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      color: cyberpunkCyan,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      color: Colors.white70,
      fontSize: 14,
    ),
    bodyMedium: TextStyle(
      color: Colors.white60,
      fontSize: 12,
    ),
    labelLarge: TextStyle(
      color: cyberpunkGreen,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: cyberpunkGray,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: cyberpunkGreen,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: cyberpunkGreen,
      foregroundColor: cyberpunkDark,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      elevation: 2,
    ),
  ),
);

import 'package:flutter/material.dart';

enum AppThemeOption { light, dark, purple, blue }

class AppTheme {
  static const Color royalPurple = Color(0xFF6C5CE7);
  static const Color deepPurple = Color(0xFF5649C0);
  static const Color softLavender = Color(0xFFF4F3FF);
  static const Color oceanBlue = Color(0xFF2563EB);

  static const List<Color> noteAccentColors = [
    Color(0xFF6C5CE7), // Purple
    Color(0xFF00B894), // Mint Green
    Color(0xFFFDCB6E), // Warm Amber
    Color(0xFFE17055), // Coral Orange
    Color(0xFF0984E3), // Sky Blue
    Color(0xFFE84393), // Rose Pink
    Color(0xFF2D3436), // Charcoal
  ];

  static const List<Color> penColors = [
    Color(0xFF1E1E2C), // Ink Black
    Color(0xFFFDCB6E), // Gold
    Color(0xFF00B894), // Emerald
    Color(0xFFE17055), // Coral
    Color(0xFF6C5CE7), // Royal Purple
    Color(0xFF0984E3), // Blue
    Color(0xFFE84393), // Pink
  ];

  static ThemeData getTheme(AppThemeOption option) {
    switch (option) {
      case AppThemeOption.dark:
        return ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: royalPurple,
            brightness: Brightness.dark,
            primary: const Color(0xFF8B7FF5),
            secondary: const Color(0xFF00CEC9),
            surface: const Color(0xFF1A1B2E),
          ),
          scaffoldBackgroundColor: const Color(0xFF111222),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      case AppThemeOption.purple:
        return ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: royalPurple,
            brightness: Brightness.light,
            primary: royalPurple,
            secondary: const Color(0xFFA29BFE),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFF3F0FF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(color: Color(0xFF1E1E2C)),
            titleTextStyle: TextStyle(
              color: Color(0xFF1E1E2C),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      case AppThemeOption.blue:
        return ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: oceanBlue,
            brightness: Brightness.light,
            primary: oceanBlue,
            secondary: const Color(0xFF0EA5E9),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFF0F6FF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(color: Color(0xFF0F172A)),
            titleTextStyle: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      case AppThemeOption.light:
        return ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: royalPurple,
            brightness: Brightness.light,
            primary: royalPurple,
            secondary: const Color(0xFF00B894),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F8FC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(color: Color(0xFF1E1E2C)),
            titleTextStyle: TextStyle(
              color: Color(0xFF1E1E2C),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
    }
  }
}

import 'package:flutter/material.dart';

class ContaColors {
  static const Color navyDeep   = Color(0xFF061829);
  static const Color navyCard   = Color(0xFF0A253D);
  static const Color navyBrand  = Color(0xFF0A314F);
  static const Color navyBorder = Color(0xFF154063);
  static const Color tealMain   = Color(0xFF00897B);
  static const Color tealBright = Color(0xFF00A896);
  static const Color tealGlow   = Color(0xFF2DD4BF);
  static const Color orangeAcc  = Color(0xFFF97316);
  static const Color roseAlert  = Color(0xFFF43F5E);
  static const Color lightBg    = Color(0xFFF1F5F9);
}

class ContaTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ContaColors.navyDeep,
    colorScheme: const ColorScheme.dark(
      primary: ContaColors.tealBright,
      secondary: ContaColors.orangeAcc,
      surface: ContaColors.navyCard,
    ),
    cardTheme: CardTheme(
      color: ContaColors.navyCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: ContaColors.navyBorder, width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ContaColors.navyCard,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: ContaColors.lightBg,
    colorScheme: const ColorScheme.light(
      primary: ContaColors.tealMain,
      secondary: ContaColors.orangeAcc,
      surface: Colors.white,
    ),
    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ContaColors.navyBrand,
      elevation: 0,
    ),
  );
}
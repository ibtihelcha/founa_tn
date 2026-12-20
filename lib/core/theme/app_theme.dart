
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF800020);
  static const Color secondary = Color(0xFF557A46);
  static const Color background = Color(0xFFFFF8F0);
  static const Color text = Color(0xFF332B2B);

  static const Color lightBordeaux = Color(0xFFF5E6EA);
  static const Color lightGreen = Color(0xFFE8EFE4);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,

    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      background: background,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: primary,
      elevation: 0,
      centerTitle: false,
    ),

    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    fontFamily: 'Roboto',
  );
}

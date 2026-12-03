import 'package:flutter/material.dart';
import 'brand.dart';

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Brand.cream,
      fontFamily: 'Barlow',
      colorScheme: const ColorScheme.light(
        primary: Brand.olive,
        onPrimary: Brand.cream,
        secondary: Brand.sage,
        surface: Brand.cream,
        onSurface: Brand.olive,
        error: Brand.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Brand.cream,
        foregroundColor: Brand.olive,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Brand.linen,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: Brand.olive,
          foregroundColor: Brand.cream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: Brand.olive,
          side: const BorderSide(color: Brand.olive, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Brand.eucalyptus),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Brand.eucalyptus),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Brand.olive, width: 1.5),
        ),
      ),
    );

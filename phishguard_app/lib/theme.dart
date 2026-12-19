import 'package:flutter/material.dart';

class Pg {
  static const paper = Color(0xFFF3F6F7);
  static const ink = Color(0xFF14202B);
  static const teal = Color(0xFF0F4C5C);
  static const safe = Color(0xFF1E8E5A);
  static const warn = Color(0xFFC77F00);
  static const scam = Color(0xFFC62F3B);
  static const review = Color(0xFF5E6B78);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Pg.teal, surface: Pg.paper),
    scaffoldBackgroundColor: Pg.paper,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: Pg.ink, displayColor: Pg.ink),
    appBarTheme: const AppBarTheme(
        backgroundColor: Pg.paper, surfaceTintColor: Colors.transparent),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}
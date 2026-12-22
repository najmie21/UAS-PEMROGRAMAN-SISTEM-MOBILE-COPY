import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF2E7D6F); // Hijau toska lembut
  static const Color income = Color(0xFF2E7D32);  // Hijau pemasukan
  static const Color expense = Color(0xFFC62828); // Merah pengeluaran
  static const Color background = Color(0xFFF6F8F7);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        scaffoldBackgroundColor: background,
        fontFamily: GoogleFonts.dmSans().fontFamily,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      );
}
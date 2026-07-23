import 'package:flutter/material.dart';

class AppTheme {
  // ── Paleta Reddy ──────────────────────────────────────────────
  static const Color rojoPrimario    = Color(0xFFF9423A); // Rojo principal
  static const Color naranjaAccento  = Color(0xFFFF6B35); // Naranja para estados "en camino"
  static const Color verdeOnline     = Color(0xFF34C759); // Driver online / éxito
  static const Color amarilloAlerta  = Color(0xFFFFCC00); // Alertas
  static const Color fondoApp        = Color(0xFFF8F9FA); // Fondo gris muy claro
  static const Color blanco          = Colors.white;
  static const Color negroTexto      = Color(0xFF1A1A1A); // Texto principal
  static const Color grisTexto       = Color(0xFF8E8E93); // Texto secundario
  static const Color grisBorde       = Color(0xFFE5E5EA); // Bordes de tarjetas
  static const Color grisFondoIcono  = Color(0xFFF2F2F7); // Fondo botones secundarios
  static const Color rojoError       = Color(0xFFFF3B30); // Error / offline

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: rojoPrimario,
      scaffoldBackgroundColor: fondoApp,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: rojoPrimario,
        primary: rojoPrimario,
        secondary: naranjaAccento,
        surface: blanco,
        error: rojoError,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: blanco,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: negroTexto),
        titleTextStyle: TextStyle(
          color: negroTexto,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: blanco,
        selectedItemColor: rojoPrimario,
        unselectedItemColor: grisTexto,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: rojoPrimario,
          foregroundColor: blanco,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: grisFondoIcono,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: rojoPrimario, width: 2),
        ),
        hintStyle: const TextStyle(color: grisTexto, fontFamily: 'Inter'),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: negroTexto, fontFamily: 'Inter'),
        displayMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: negroTexto, fontFamily: 'Inter'),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: negroTexto, fontFamily: 'Inter'),
        bodyLarge: TextStyle(fontSize: 16, color: negroTexto, fontFamily: 'Inter'),
        bodyMedium: TextStyle(fontSize: 14, color: grisTexto, fontFamily: 'Inter'),
        labelSmall: TextStyle(fontSize: 12, color: grisTexto, fontFamily: 'Inter'),
      ),
    );
  }
}

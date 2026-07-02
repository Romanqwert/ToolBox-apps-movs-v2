import 'package:flutter/material.dart';

/// Paleta y tema central de la aplicacion Toolbox App.
///
/// Paleta pastel cálida (beige + salmón como base) con un acento
/// "dusty"/apagado distinto por herramienta, para que cada una siga
/// siendo identificable en la grilla del Home sin perder cohesión.
/// Cada acento de herramienta tiene, cuando aplica, una variante
/// "Fondo" muy clara pensada para fondos y contenedores suaves.
class AppTheme {
  // --- Neutros cálidos (beige) ---
  static const Color background = Color(0xFFF5ECDD); // fondo general (beige)
  static const Color surface = Color(0xFFFFF8F0); // tarjetas / inputs (crema)
  static const Color divider = Color(0xFFE4D5C2);

  // --- Texto (reemplaza los Colors.black54/38/45/87 dispersos) ---
  static const Color ink = Color(0xFF3F3128); // texto principal
  static const Color inkSecondary = Color(0xFF7C6A5C); // texto secundario
  static const Color inkMuted = Color(0xFFB0A192); // hints / pies de página

  // --- Marca (salmón) ---
  static const Color primary = Color(0xFFD97A61);
  static const Color primaryDark = Color(0xFFC15D45);
  static const Color primaryLight = Color(0xFFF6D9CC);

  // --- Semántico ---
  static const Color error = Color(0xFFB5533C);

  // --- Acentos por herramienta ---
  static const Color masculino = Color(0xFF6C93B8);
  static const Color masculinoFondo = Color(0xFFEAF2F8);

  static const Color femenino = Color(0xFFC9748C);
  static const Color femeninoFondo = Color(0xFFFBEAF0);

  static const Color joven = Color(0xFF7FA06B);
  static const Color adulto = Color(0xFFCE9046);
  static const Color anciano = Color(0xFF8C7686);

  static const Color clima = Color(0xFF5D9FB0);
  static const Color pokemonAmarillo = Color(0xFFE9C158);
  static const Color pokemonAzul = Color(0xFF5E76A8);
  static const Color universidades = Color(0xFFB96C4D);
  static const Color noticias = Color(0xFF4F8F82);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: primary,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // Corrige el bug de UI donde el SnackBar se "montaba" sobre la barra
      // de navegación del sistema: el comportamiento por defecto (fixed)
      // ignora el área segura inferior. `floating` sí la respeta.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

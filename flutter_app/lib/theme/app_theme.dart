import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Paleta principal inspirada en la imagen: Aqua/Teal + Ámbar
  static const Color primaryColor   = Color(0xFF00B8D4); // Aqua principal
  static const Color secondaryColor = Color(0xFF26C6DA); // Aqua claro
  static const Color accentColor    = Color(0xFFFFA000); // Ámbar (banda/llamadas)

  static const Color successColor = Color(0xFF2ECC71);  // Verde éxito
  static const Color warningColor = Color(0xFFFFB300);  // Ámbar vivo (aviso)
  static const Color errorColor   = Color(0xFFE53935);  // Rojo error

  // Tema claro: blancos fríos con matiz aqua y tarjetas celestes
  static const Color lightBackground      = Color(0xFFFFFFFF); // Blanco
  static const Color lightSurface         = Color(0xFFF6FBFC); // Blanco con matiz aqua
  static const Color lightCardBackground  = Color(0xFFE5F6F8); // Aqua muy suave (tarjetas)
  static const Color lightTextPrimary     = Color(0xFF073B4C); // Teal profundo (texto)
  static const Color lightTextSecondary   = Color(0xFF5F7D8A); // Gris azulado
  static const Color lightSeparator       = Color(0xFFB5E3EA); // Separador aqua suave

  // Tema oscuro: negros teal profundos
  static const Color darkBackground      = Color(0xFF001F24); // Casi negro con tinte teal
  static const Color darkSurface         = Color(0xFF012A30); // Superficie oscura teal
  static const Color darkCardBackground  = Color(0xFF07343B); // Tarjetas oscuras teal
  static const Color darkTextPrimary     = Color(0xFFE6FDFF); // Blanco azulado
  static const Color darkTextSecondary   = Color(0xFF89AAB2); // Gris azulado
  static const Color darkSeparator       = Color(0xFF1E4B52); // Separador oscuro

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: lightSurface,
        onSurface: lightTextPrimary,
        error: errorColor,
      ),
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: lightSeparator,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: lightTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
        iconTheme: IconThemeData(
          color: primaryColor,
          size: 24,
        ),
        actionsIconTheme: IconThemeData(
          color: primaryColor,
          size: 24,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightCardBackground,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.37,
        ),
        displayMedium: TextStyle(
          color: lightTextPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.36,
        ),
        displaySmall: TextStyle(
          color: lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.35,
        ),
        headlineLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.38,
        ),
        headlineMedium: TextStyle(
          color: lightTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
        headlineSmall: TextStyle(
          color: lightTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
        ),
        titleLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.32,
        ),
        titleMedium: TextStyle(
          color: lightTextPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.24,
        ),
        titleSmall: TextStyle(
          color: lightTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.08,
        ),
        bodyLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
        ),
        bodyMedium: TextStyle(
          color: lightTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.32,
        ),
        bodySmall: TextStyle(
          color: lightTextSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        labelLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.24,
        ),
        labelMedium: TextStyle(
          color: lightTextSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.08,
        ),
        labelSmall: TextStyle(
          color: lightTextSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.07,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.41,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: Colors.transparent,
          side: const BorderSide(color: primaryColor, width: 1),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.41,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.41,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightCardBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: lightSeparator, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: lightSeparator, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        labelStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
          color: lightTextSecondary,
        ),
        hintStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
          color: lightTextSecondary,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: darkSurface,
        onSurface: darkTextPrimary,
        error: errorColor,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: darkSeparator,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: darkTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
        iconTheme: IconThemeData(
          color: primaryColor,
          size: 24,
        ),
        actionsIconTheme: IconThemeData(
          color: primaryColor,
          size: 24,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCardBackground,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.37,
        ),
        displayMedium: TextStyle(
          color: darkTextPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.36,
        ),
        displaySmall: TextStyle(
          color: darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.35,
        ),
        headlineLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.38,
        ),
        headlineMedium: TextStyle(
          color: darkTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.41,
        ),
        headlineSmall: TextStyle(
          color: darkTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
        ),
        titleLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.32,
        ),
        titleMedium: TextStyle(
          color: darkTextPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.24,
        ),
        titleSmall: TextStyle(
          color: darkTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.08,
        ),
        bodyLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
        ),
        bodyMedium: TextStyle(
          color: darkTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.32,
        ),
        bodySmall: TextStyle(
          color: darkTextSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        labelLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.24,
        ),
        labelMedium: TextStyle(
          color: darkTextSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.08,
        ),
        labelSmall: TextStyle(
          color: darkTextSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.07,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.black,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.41,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: Colors.transparent,
          side: const BorderSide(color: primaryColor, width: 1),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.41,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.41,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCardBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: darkSeparator, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: darkSeparator, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        labelStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
          color: darkTextSecondary,
        ),
        hintStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.41,
          color: darkTextSecondary,
        ),
      ),
    );
  }

  // Colores del menú (coherentes con la paleta)
  static const Map<String, Color> menuColors = {
    'home': primaryColor,      // Aqua
    'courses': primaryColor,   // Aqua
    'exams': primaryColor,      // Ámbar (resalta)
    'progress': primaryColor,// Aqua claro
    'schedule': primaryColor,  // Ámbar aviso
    'messages': primaryColor,  // Aqua
    'library': primaryColor,    // Ámbar
    'settings': Color(0xFF5F7D8A), // Gris azulado secundario
  };

  // Espaciados
  static const double spacingXS = 4.0;
  static const double spacingS  = 8.0;
  static const double spacingM  = 16.0;
  static const double spacingL  = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Radios
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
}

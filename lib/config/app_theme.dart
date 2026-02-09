import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Paleta de colores personalizada
  // Colores principales
  static const Color cyan = Color(0xFF0098FF); // Cyan brillante
  static const Color cyanLight = Color(0xFF67C4F9); // Cyan claro
  static const Color deepBlue = Color(0xFF0027A5); // Azul profundo
  static const Color skyBlue = Color(0xFF1877A0); // Azul cielo
  
  // Colores de fondo
  static const Color backgroundLight = Color(0xFFF8FBFF);
  static const Color backgroundDark = Color(0xFF0A1929);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF132F4C);
  
  // Colores de acento
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentTeal = Color(0xFF00C4B4);
  
  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [cyan, deepBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentCyan, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Tema claro
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: cyan,
      primaryContainer: cyanLight,
      secondary: deepBlue,
      secondaryContainer: skyBlue,
      tertiary: accentTeal,
      surface: surfaceLight,
      surfaceContainerHighest: Color(0xFFE3F2FD),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF0A1929),
      error: Color(0xFFD32F2F),
      outline: Color(0xFFB0BEC5),
    ),
    scaffoldBackgroundColor: backgroundLight,
    
    // Fuente Roboto para toda la app
    textTheme: GoogleFonts.robotoTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.roboto(fontSize: 57, fontWeight: FontWeight.w400, color: Color(0xFF0A1929)),
      displayMedium: GoogleFonts.roboto(fontSize: 45, fontWeight: FontWeight.w400, color: Color(0xFF0A1929)),
      displaySmall: GoogleFonts.roboto(fontSize: 36, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      headlineLarge: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.w600, color: Color(0xFF0A1929)),
      headlineMedium: GoogleFonts.roboto(fontSize: 28, fontWeight: FontWeight.w600, color: Color(0xFF0A1929)),
      headlineSmall: GoogleFonts.roboto(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF0A1929)),
      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      titleMedium: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      titleSmall: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      bodyLarge: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF37474F)),
      bodyMedium: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF37474F)),
      bodySmall: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF546E7A)),
      labelLarge: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      labelMedium: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF0A1929)),
      labelSmall: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF546E7A)),
    ),
    
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: cyan,
      foregroundColor: Colors.white,
      titleTextStyle: GoogleFonts.roboto(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    
    cardTheme: CardThemeData(
      elevation: 3,
      shadowColor: cyan.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: surfaceLight,
      surfaceTintColor: cyanLight.withValues(alpha: 0.05),
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 2,
        backgroundColor: cyan,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: cyan,
        side: BorderSide(color: cyan, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: cyan,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: cyan,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFFF5F9FC),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFB0BEC5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cyan, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFD32F2F)),
      ),
      labelStyle: GoogleFonts.roboto(color: Color(0xFF546E7A)),
      hintStyle: GoogleFonts.roboto(color: Color(0xFF90A4AE)),
    ),
    
    chipTheme: ChipThemeData(
      backgroundColor: cyanLight.withValues(alpha: 0.2),
      selectedColor: cyan,
      labelStyle: GoogleFonts.roboto(color: deepBlue),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: cyan,
      unselectedItemColor: Color(0xFF90A4AE),
      selectedLabelStyle: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
  
  // Tema oscuro
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: accentCyan,
      primaryContainer: cyan,
      secondary: cyanLight,
      secondaryContainer: skyBlue,
      tertiary: accentTeal,
      surface: surfaceDark,
      surfaceContainerHighest: Color(0xFF1A2F45),
      onPrimary: Color(0xFF0A1929),
      onSecondary: Colors.white,
      onSurface: Color(0xFFE3F2FD),
      error: Color(0xFFEF5350),
      outline: Color(0xFF546E7A),
    ),
    scaffoldBackgroundColor: backgroundDark,
    
    // Fuente Roboto para toda la app (modo oscuro)
    textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.roboto(fontSize: 57, fontWeight: FontWeight.w400, color: Color(0xFFE3F2FD)),
      displayMedium: GoogleFonts.roboto(fontSize: 45, fontWeight: FontWeight.w400, color: Color(0xFFE3F2FD)),
      displaySmall: GoogleFonts.roboto(fontSize: 36, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      headlineLarge: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.w600, color: Color(0xFFE3F2FD)),
      headlineMedium: GoogleFonts.roboto(fontSize: 28, fontWeight: FontWeight.w600, color: Color(0xFFE3F2FD)),
      headlineSmall: GoogleFonts.roboto(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFFE3F2FD)),
      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      titleMedium: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      titleSmall: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      bodyLarge: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFFB0BEC5)),
      bodyMedium: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFB0BEC5)),
      bodySmall: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF90A4AE)),
      labelLarge: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      labelMedium: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFE3F2FD)),
      labelSmall: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF90A4AE)),
    ),
    
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: surfaceDark,
      foregroundColor: accentCyan,
      titleTextStyle: GoogleFonts.roboto(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: accentCyan,
      ),
      iconTheme: IconThemeData(color: accentCyan),
    ),
    
    cardTheme: CardThemeData(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: surfaceDark,
      surfaceTintColor: accentCyan.withValues(alpha: 0.05),
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 3,
        backgroundColor: accentCyan,
        foregroundColor: backgroundDark,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accentCyan,
        side: BorderSide(color: accentCyan, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accentCyan,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: GoogleFonts.roboto(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accentCyan,
      foregroundColor: backgroundDark,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF1A2F45),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF546E7A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF37474F)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accentCyan, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFFEF5350)),
      ),
      labelStyle: GoogleFonts.roboto(color: Color(0xFF90A4AE)),
      hintStyle: GoogleFonts.roboto(color: Color(0xFF546E7A)),
    ),
    
    chipTheme: ChipThemeData(
      backgroundColor: cyan.withValues(alpha: 0.2),
      selectedColor: accentCyan,
      labelStyle: GoogleFonts.roboto(color: accentCyan),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surfaceDark,
      selectedItemColor: accentCyan,
      unselectedItemColor: Color(0xFF546E7A),
      selectedLabelStyle: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}

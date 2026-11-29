import 'package:material_ui/material_ui.dart';

class AppTheme {
  // Brand colors
  static const Color primary = Color(0xFF4285F4);
  static const Color background = Color(0xFFEAF4FF);
  static const Color statistics = Color(0xFFDCEBFF);
  static const Color settings = Color(0xFFE8EDF3);

  // Text colors
  static const Color textPrimary = Color(0xFF173B70);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color disabled = Color(0xFFADB8C5);

  // Other colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFBDD5F5);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: background,

      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: white,
        secondary: statistics,
        onSecondary: textPrimary,
        surface: white,
        onSurface: textPrimary,
        error: Color(0xFFE53935),
        onError: white,
      ),

      appBarTheme: const AppBarTheme(backgroundColor: background, foregroundColor: textPrimary, elevation: 0, centerTitle: true),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          disabledBackgroundColor: disabled,
          disabledForegroundColor: white,
          elevation: 2,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      cardTheme: CardThemeData(
        color: white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      dividerColor: border,

      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
      ),
    );
  }
}

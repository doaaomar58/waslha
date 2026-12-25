import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color ink = Color(0xFF16161A);
  static const Color orange = Color(0xFFFF6A2B);
  static const Color orangeSoft = Color(0xFFFFE8DC);
  static const Color background = Color(0xFFF4F3F0);
  static const Color muted = Color(0xFF6B6B73);
  static const Color line = Color(0xFFECEAE6);
  static const Color green = Color(0xFF1FA971);
  static const Color greenSoft = Color(0xFFDDF5EA);
  static const Color red = Color(0xFFE5484D);
  static const Color redSoft = Color(0xFFFDE7E8);
  static const Color yellow = Color(0xFFFFF3CC);
  static const Color yellowText = Color(0xFF8A5A00);
  static const Color dark = Color(0xFF1C1C20);
  static const Color darkSurface = Color(0xFF2A2A30);
}

class AppTheme {
  static const String fontFamily = 'Cairo';

  static OutlineInputBorder _inputBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.orange,
        onPrimary: Colors.white,
        secondary: AppColors.orangeSoft,
        onSecondary: AppColors.ink,
        surface: Colors.white,
        onSurface: AppColors.ink,
        error: AppColors.red,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: _inputBorder(AppColors.line, 1),
        enabledBorder: _inputBorder(AppColors.line, 1),
        focusedBorder: _inputBorder(AppColors.orange, 1.5),
        errorBorder: _inputBorder(AppColors.red, 1),
        focusedErrorBorder: _inputBorder(AppColors.red, 1.5),
      ),
    );
  }
}

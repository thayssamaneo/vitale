import 'package:material_ui/material_ui.dart';

abstract final class VitaleTheme {
  static const primary = Color(0xFF00685F);
  static const secondary = Color(0xFF99EBE3);
  static const tertiary = Color(0xFFEA580C);
  static const neutral = Color(0xFF1C1917);
  static const background = Color(0xFFFFF8F5);

  static ThemeData get light {
    final baseTextTheme = ThemeData.light().textTheme.apply(
      bodyColor: neutral,
      displayColor: neutral,
    );
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      tertiary: tertiary,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      textTheme: baseTextTheme.copyWith(
        bodySmall: baseTextTheme.bodySmall?.copyWith(fontSize: 16),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontSize: 18),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontSize: 20),
        labelSmall: baseTextTheme.labelSmall?.copyWith(fontSize: 16),
        labelMedium: baseTextTheme.labelMedium?.copyWith(fontSize: 17),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: baseTextTheme.titleSmall?.copyWith(fontSize: 18),
        titleMedium: baseTextTheme.titleMedium?.copyWith(fontSize: 20),
        titleLarge: baseTextTheme.titleLarge?.copyWith(fontSize: 22),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontSize: 28),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontSize: 32),
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontSize: 36),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: neutral,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: neutral,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF3EFEC),
        labelStyle: const TextStyle(fontSize: 18, color: neutral),
        hintStyle: const TextStyle(fontSize: 16, color: Color(0xFF625D59)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFB8AEA7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFB8AEA7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFB42318)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFB42318), width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFC9C1BB)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: primary,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: Color(0xFF625D59), width: 1.5),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return Colors.white;
        }),
      ),
    );
  }
}

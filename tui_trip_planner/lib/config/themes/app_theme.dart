import 'package:material_ui/material_ui.dart';

import 'style_guide.dart';

abstract final class AppTheme {
  static final _textTheme = const TextTheme(
    displayLarge: TextStyle(
      fontSize: 72,
      fontWeight: FontWeight.w900,
      letterSpacing: 0,
    ),
    displayMedium: TextStyle(
      fontSize: 64,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    displaySmall: TextStyle(
      fontSize: 56,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    headlineLarge: TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    headlineMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    labelLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    ),
    labelMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    labelSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      letterSpacing: 0,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      letterSpacing: 0,
    ),
  ).apply(bodyColor: StyleGuide.textColor, displayColor: StyleGuide.textColor);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    textTheme: _textTheme,
    scaffoldBackgroundColor: StyleGuide.backgroundColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: StyleGuide.primaryColor,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: StyleGuide.surfaceColor,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: _textTheme.labelLarge,
    ),
    cardTheme: CardThemeData(
      color: StyleGuide.surfaceColor,
      elevation: 1,
      shadowColor: const Color(0x140B1F3B),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: StyleGuide.cardRadius,
        side: const BorderSide(color: StyleGuide.borderColor),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: StyleGuide.surfaceColor,
      labelStyle: _textTheme.bodySmall?.copyWith(
        color: StyleGuide.mutedTextColor,
        fontWeight: FontWeight.w500,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: StyleGuide.fieldRadius,
        borderSide: const BorderSide(color: StyleGuide.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: StyleGuide.fieldRadius,
        borderSide: const BorderSide(color: StyleGuide.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: StyleGuide.fieldRadius,
        borderSide: const BorderSide(color: StyleGuide.primaryColor, width: 2),
      ),
      prefixIconColor: StyleGuide.primaryColor,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: StyleGuide.primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: _textTheme.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(textStyle: _textTheme.labelMedium),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: _textTheme.labelMedium),
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:tui_trip_planner/config/themes/style_guide.dart';

abstract final class AppTheme {
  static final _baseTextTheme = const TextTheme(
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
  );

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final seeded = ColorScheme.fromSeed(
      seedColor: StyleGuide.primaryColor,
      brightness: brightness,
    );
    final colors = isLight
        ? seeded.copyWith(
            primary: StyleGuide.primaryColor,
            onPrimary: Colors.white,
            surface: StyleGuide.surfaceColor,
            surfaceContainerLowest: StyleGuide.backgroundColor,
            onSurface: StyleGuide.textColor,
            onSurfaceVariant: StyleGuide.mutedTextColor,
            primaryContainer: StyleGuide.primaryContainerColor,
            tertiaryContainer: StyleGuide.successContainerColor,
            onTertiaryContainer: StyleGuide.successColor,
            outlineVariant: StyleGuide.borderColor,
          )
        : seeded.copyWith(
            tertiaryContainer: const Color(0xFF143D2B),
            onTertiaryContainer: const Color(0xFFADF4C6),
          );
    final textTheme = _baseTextTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      textTheme: textTheme,
      scaffoldBackgroundColor: isLight
          ? colors.surfaceContainerLowest
          : colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.labelLarge,
      ),
      cardTheme: CardThemeData(
        color: isLight ? colors.surface : colors.surfaceContainer,
        elevation: 1,
        shadowColor: const Color(0x140B1F3B),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: StyleGuide.cardRadius,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        labelStyle: textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: StyleGuide.fieldRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: StyleGuide.fieldRadius,
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: StyleGuide.fieldRadius,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        prefixIconColor: colors.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size.fromHeight(52),
          textStyle: textTheme.labelMedium,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(textStyle: textTheme.labelMedium),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelMedium),
      ),
    );
  }
}

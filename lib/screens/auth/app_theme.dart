import 'package:flutter/material.dart';

/// EduBridge visual identity using the exact purple palette extracted
/// from Ahmed's Masar project: primary #8B5CF6, hover #A78BFA,
/// light #C4B5FD, dark #6D28D9, dark backgrounds #0D0B16/#131020/
/// #19162A/#252039, text #F8FAFC/#B8B5CC and border #35304A.
/// Light surfaces are derived from the same violet (#F4EFFF/#E1D7FF).
class AppTheme {
  AppTheme._();
  static const fontFamily = 'ArefRuqaa';
  static const primary = Color(0xFF8B5CF6);
  static const deepPurple = Color(0xFF6D28D9);
  static const accent = Color(0xFFA78BFA);
  static const primaryLight = Color(0xFFC4B5FD);
  static const success = Color(0xFF34D399);
  static const warning = Color(0xFFFBBF24);
  static const danger = Color(0xFFFB7185);
  static const info = Color(0xFF60A5FA);
  static const lightContainer = Color(0xFFE1D7FF);
  static const lightBorder = Color(0xFFD8CCFF);

  static TextTheme _textTheme(Color color) {
    TextStyle style(double size, [FontWeight weight = FontWeight.normal]) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          height: 1.45,
          color: color,
        );
    return TextTheme(
      displayLarge: style(42, FontWeight.bold),
      displayMedium: style(36, FontWeight.bold),
      displaySmall: style(32, FontWeight.bold),
      headlineLarge: style(30, FontWeight.bold),
      headlineMedium: style(27, FontWeight.bold),
      headlineSmall: style(24, FontWeight.bold),
      titleLarge: style(22, FontWeight.bold),
      titleMedium: style(19, FontWeight.bold),
      titleSmall: style(17, FontWeight.bold),
      bodyLarge: style(18),
      bodyMedium: style(16),
      bodySmall: style(14),
      labelLarge: style(16, FontWeight.bold),
      labelMedium: style(14, FontWeight.bold),
      labelSmall: style(13, FontWeight.bold),
    );
  }

  static ThemeData _theme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffold,
    required Color inputFill,
  }) {
    final textTheme = _textTheme(colorScheme.onSurface);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      brightness: brightness,
      fontFamily: fontFamily,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: scaffold,
      colorScheme: colorScheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colorScheme.primary),
        titleTextStyle: textTheme.titleLarge,
      ),
      iconTheme: IconThemeData(color: colorScheme.primary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: colorScheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: border(colorScheme.outlineVariant),
        enabledBorder: border(colorScheme.outlineVariant),
        focusedBorder: border(colorScheme.primary, 1.6),
        errorBorder: border(colorScheme.error),
        focusedErrorBorder: border(colorScheme.error, 1.6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brightness == Brightness.light
              ? deepPurple
              : colorScheme.primary,
          foregroundColor: brightness == Brightness.light
              ? Colors.white
              : colorScheme.onPrimary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary, width: 1.4),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        selectedLabelStyle: textTheme.labelMedium,
        unselectedLabelStyle: textTheme.labelMedium,
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        indicatorColor: colorScheme.primary,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: deepPurple,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: lightBorder,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.primary
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStatePropertyAll(colorScheme.primary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _theme(
    brightness: Brightness.light,
    scaffold: const Color(0xFFF4EFFF),
    inputFill: const Color(0xFFFFFFFF),
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: lightContainer,
      onPrimaryContainer: deepPurple,
      secondary: deepPurple,
      onSecondary: Colors.white,
      secondaryContainer: lightBorder,
      onSecondaryContainer: deepPurple,
      tertiary: accent,
      surface: Colors.white,
      onSurface: Color(0xFF1E1733),
      onSurfaceVariant: Color(0xFF5F5878),
      surfaceContainerHighest: Color(0xFFE1D7FF),
      outline: Color(0xFFA78BFA),
      outlineVariant: lightBorder,
      error: danger,
      onError: Color(0xFF3B0714),
    ),
  );

  static final ThemeData darkTheme = _theme(
    brightness: Brightness.dark,
    scaffold: const Color(0xFF0D0B16),
    inputFill: const Color(0xFF252039),
    colorScheme: const ColorScheme.dark(
      primary: primaryLight,
      onPrimary: Color(0xFF1E1733),
      primaryContainer: deepPurple,
      onPrimaryContainer: Color(0xFFF8FAFC),
      secondary: accent,
      onSecondary: Color(0xFF1E1733),
      secondaryContainer: Color(0xFF252039),
      onSecondaryContainer: primaryLight,
      tertiary: primary,
      surface: Color(0xFF19162A),
      onSurface: Color(0xFFF8FAFC),
      onSurfaceVariant: Color(0xFFB8B5CC),
      surfaceContainerHighest: Color(0xFF252039),
      outline: Color(0xFF35304A),
      outlineVariant: Color(0xFF35304A),
      error: danger,
      onError: Color(0xFF3B0714),
    ),
  );
}

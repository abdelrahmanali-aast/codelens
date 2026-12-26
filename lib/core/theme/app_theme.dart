import 'package:flutter/material.dart';

/// All colors and component styles of the app live here.
class AppTheme {
  static const accent = Color(0xFF2F81F7);
  static const navy = Color(0xFF0D1117);
  static const radius = 12.0;

  static final dark = _build(
    brightness: Brightness.dark,
    background: navy,
    surface: const Color(0xFF161B22),
    border: const Color(0xFF30363D),
    primary: accent,
    text: const Color(0xFFE6EDF3),
    muted: const Color(0xFF8B949E),
  );

  static final light = _build(
    brightness: Brightness.light,
    background: const Color(0xFFF6F8FA),
    surface: Colors.white,
    border: const Color(0xFFD0D7DE),
    primary: const Color(0xFF0969DA),
    text: const Color(0xFF1F2328),
    muted: const Color(0xFF59636E),
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color border,
    required Color primary,
    required Color text,
    required Color muted,
  }) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: Colors.white,
          secondaryContainer: primary.withValues(alpha: 0.18),
          onSecondaryContainer: text,
          surface: background,
          surfaceContainerLow: surface,
          surfaceContainer: surface,
          surfaceContainerHigh: surface,
          surfaceContainerHighest: border.withValues(alpha: 0.5),
          onSurface: text,
          onSurfaceVariant: muted,
          outline: muted,
          outlineVariant: border,
        );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: BorderSide(color: border)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: inputBorder(border),
        enabledBorder: inputBorder(border),
        focusedBorder: inputBorder(primary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: text,
          side: BorderSide(color: border),
          shape: shape,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: text, fontSize: 12),
        ),
      ),
      dividerTheme: DividerThemeData(color: border),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_tokens.dart';

const _cyan = Color(0xFF0891B2);
const _mist = Color(0xFFE6F6FA);
const _ink = Color(0xFF0F2530);
const _red = Color(0xFFE5484D);

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: _cyan).copyWith(
      primary: _cyan,
      surface: Colors.white,
      onSurface: _ink,
      outlineVariant: const Color(0xFFD9E4E9),
      error: _red,
      inverseSurface: _ink,
      onInverseSurface: Colors.white,
      inversePrimary: const Color(0xFF67D0E6),
    ),
    AppTokens.light,
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: _cyan,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF22B5D6),
      surface: const Color(0xFF0A1A22),
      onSurface: _mist,
      outlineVariant: const Color(0xFF25414E),
      error: const Color(0xFFFF8A8E),
      inverseSurface: _mist,
      onInverseSurface: _ink,
      inversePrimary: const Color(0xFF0E7490),
    ),
    AppTokens.dark,
  );

  static ThemeData _build(ColorScheme colors, AppTokens tokens) {
    final base = ThemeData(
      colorScheme: colors,
      // Hind Siliguri draws both Bangla and Latin, so mixed text lines up.
      fontFamily: 'HindSiliguri',
      extensions: [tokens],
    );
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: text.titleMedium?.copyWith(height: 1.35),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
        bodySmall: text.bodySmall?.copyWith(fontSize: 13, color: tokens.muted),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? tokens.accent
                : colors.outlineVariant,
          ),
        ),
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? tokens.accent
              : colors.surface,
        ),
        labelStyle: text.labelLarge?.copyWith(color: tokens.muted),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: tokens.onAccent),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.accent,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: tokens.onAccent,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        actionTextColor: colors.inversePrimary,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.md),
        ),
      ),
    );
  }
}

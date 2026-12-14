import 'package:flutter/material.dart';

import 'constants.dart';

abstract final class AppTheme {
  static ColorScheme colors(String paletteId, Brightness brightness) =>
      ColorScheme.fromSeed(
        seedColor: Color(GameConstants.paletteSeeds[paletteId] ??
            GameConstants.paletteSeeds[GameConstants.warm]!),
        brightness: brightness,
      );

  static ThemeData build(String paletteId, Brightness brightness) {
    final scheme = colors(paletteId, brightness);
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: GameConstants.fontFamily,
      fontFamilyFallback: const [GameConstants.fontFamilyFallback],
    );
    final text = theme.textTheme;
    final buttons = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
          Size.square(GameConstants.minAppHitSize)),
      shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    );
    return theme.copyWith(
      textTheme: text.copyWith(
        headlineLarge: _bold(text.headlineLarge),
        headlineMedium: _bold(text.headlineMedium),
        headlineSmall: _bold(text.headlineSmall),
        titleLarge: _bold(text.titleLarge),
        titleMedium: _bold(text.titleMedium),
        titleSmall: _bold(text.titleSmall),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerHigh,
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttons),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttons),
      textButtonTheme: TextButtonThemeData(style: buttons),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      chipTheme: theme.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme:
          NavigationBarThemeData(backgroundColor: scheme.surfaceContainer),
    );
  }

  static TextStyle? _bold(TextStyle? base) => base?.copyWith(
      fontFamily: GameConstants.fontFamily,
      fontFamilyFallback: const [GameConstants.fontFamilyFallback],
      fontWeight: FontWeight.w700);
}

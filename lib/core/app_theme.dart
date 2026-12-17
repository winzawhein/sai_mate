import 'package:flutter/material.dart';

import 'app_style.dart';
import '../presentation/form_chrome.dart';

abstract final class AppTheme {
  static ThemeData get light => _theme(false);
  static ThemeData get dark => _theme(true);

  static ThemeData _theme(bool dark) {
    final background = dark ? const Color(0xff191919) : paper;
    final card = dark ? const Color(0xff222221) : const Color(0xfffffaef);
    final scheme = ColorScheme.fromSeed(
      seedColor: ledgerRed,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: dark ? coral : ledgerRed,
      onPrimary: dark ? const Color(0xff260504) : Colors.white,
      surface: background,
      onSurface: dark ? const Color(0xfffff6e9) : const Color(0xff211b17),
      surfaceContainerHigh: card,
      surfaceContainer: card,
      surfaceContainerLow: card,
      surfaceContainerLowest: card,
      secondaryContainer: dark ? const Color(0xff412726) : blush,
      outlineVariant: dark ? const Color(0xff595653) : line,
      onSurfaceVariant: dark ? const Color(0xffd4cdc4) : muted,
    );
    RoundedRectangleBorder shape(double radius) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: BorderSide(color: color),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'serif',
      fontFamilyFallback: const ['Noto Sans Myanmar'],
      dividerColor: scheme.outlineVariant,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontFamily: "serif",
          fontFamilyFallback: const ['Noto Sans Myanmar'],
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: card,
        indicatorColor: scheme.secondaryContainer,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape(
          12,
        ).copyWith(side: BorderSide(color: scheme.outlineVariant, width: .7)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: shape(10),
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            color: s.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.primary,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          backgroundColor: ledgerRed,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: 'serif',
            fontFamilyFallback: ['Noto Sans Myanmar'],
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: shape(14)),
      ),
      segmentedButtonTheme: formSegments(dark),
      dialogTheme: DialogThemeData(backgroundColor: card, shape: shape(19)),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
    );
  }
}

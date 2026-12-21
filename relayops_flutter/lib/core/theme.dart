// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:relayops_client/relayops_client.dart';

/// Every colour the app draws with.
abstract final class AppColors {
  static const background = Color(0xFF0B1020);
  static const surface = Color(0xFF141B30);
  static const surfaceHigh = Color(0xFF1C2542);
  static const outline = Color(0xFF2A3558);
  static const accent = Color(0xFF3D7BFF);
  static const accentLight = Color(0xFF6EA0FF);
  static const text = Color(0xFFEEF1FA);
  static const textMuted = Color(0xFF9AA6C7);

  static const critical = Color(0xFFFF5263);
  static const high = Color(0xFFFF8F40);
  static const medium = Color(0xFFF5C451);
  static const low = Color(0xFF4CC38A);

  static Color priority(Priority value) => switch (value) {
    Priority.critical => critical,
    Priority.high => high,
    Priority.medium => medium,
    Priority.low => low,
  };
}

/// Gaps and paddings, in steps of four.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const card = BorderRadius.all(Radius.circular(16));
  static const control = BorderRadius.all(Radius.circular(14));
}

/// The dark-first theme.
ThemeData buildTheme() {
  final colors =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.accent,
        onPrimary: Colors.white,
        surface: AppColors.background,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.textMuted,
        surfaceContainerLow: AppColors.surface,
        surfaceContainer: AppColors.surface,
        surfaceContainerHigh: AppColors.surfaceHigh,
        surfaceContainerHighest: AppColors.surfaceHigh,
        outline: AppColors.outline,
        outlineVariant: AppColors.outline,
        error: AppColors.critical,
      );
  final base = ThemeData(colorScheme: colors, fontFamily: 'Inter');
  final text = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
    ),
  );
  // Component themes are not merged with the sizes of the text theme, so
  // these styles set their own.
  TextStyle style(double size, [FontWeight weight = FontWeight.w600]) =>
      TextStyle(fontFamily: 'Inter', fontSize: size, fontWeight: weight);
  const buttonShape = RoundedRectangleBorder(borderRadius: AppRadius.control);
  const buttonSize = Size.fromHeight(52);

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.control,
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: style(20).copyWith(color: AppColors.text),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: inputBorder(AppColors.outline),
      enabledBorder: inputBorder(AppColors.outline),
      focusedBorder: inputBorder(AppColors.accent, 2),
      errorBorder: inputBorder(AppColors.critical),
      focusedErrorBorder: inputBorder(AppColors.critical, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: style(16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        side: const BorderSide(color: AppColors.outline),
        foregroundColor: AppColors.text,
        textStyle: style(16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accentLight,
        textStyle: style(14),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: style(
        14,
        FontWeight.w400,
      ).copyWith(color: AppColors.text),
      shape: buttonShape,
    ),
  );
}

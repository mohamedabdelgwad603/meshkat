import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';

// Provides the app-wide Material theme built on the Mishkat palette.
class AppTheme {
  AppTheme._();

  // Builds the theme for the palette in use, light or dark.
  static ThemeData current() {
    final brightness = ColorsManager.isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: FontManager.ui,
      scaffoldBackgroundColor: ColorsManager.greyBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ColorsManager.brandDeep,
        brightness: brightness,
        primary: ColorsManager.primary,
        onPrimary: ColorsManager.white,
        secondary: ColorsManager.secondry,
        surface: ColorsManager.surface,
        onSurface: ColorsManager.onSurface,
        error: ColorsManager.red,
      ),
      splashFactory: InkSparkle.splashFactory,
      dividerColor: ColorsManager.divider,
      sliderTheme: const SliderThemeData(
        activeTrackColor: ColorsManager.secondry,
        thumbColor: ColorsManager.secondry,
        inactiveTrackColor: ColorsManager.whiteBorder,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ColorsManager.surface,
        surfaceTintColor: ColorsManager.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ColorsManager.surface,
        surfaceTintColor: ColorsManager.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ColorsManager.brandDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

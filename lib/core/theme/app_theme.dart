import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static const radius = 14.0;

  static ThemeData get current {
    final brightness = isDarkTheme ? Brightness.dark : Brightness.light;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    OutlineInputBorder border(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: c, width: w));
    const buttonText = TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 15);
    return ThemeData(
      fontFamily: 'Cairo',
      colorScheme: ColorScheme.fromSeed(seedColor: mainColor, brightness: brightness).copyWith(
        primary: mainColor,
        onPrimary: onMainColor,
        surface: surfaceColor,
        onSurface: textColor,
        onSurfaceVariant: mutedColor,
        // Without these, dialogs and menus get a cream tint from the yellow.
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: surfaceColor,
        surfaceContainerLow: surfaceColor,
        surfaceContainer: surfaceColor,
        surfaceContainerHigh: surfaceColor,
        surfaceContainerHighest: pageColor,
        primaryContainer: softColor,
        onPrimaryContainer: textColor,
        secondaryContainer: softColor,
        onSecondaryContainer: textColor,
        outline: mutedColor,
        outlineVariant: lineColor,
        error: dangerColor,
      ),
      scaffoldBackgroundColor: pageColor,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: lineColor)),
        titleTextStyle:
            TextStyle(fontFamily: 'Cairo', color: textColor, fontSize: 19, fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: lineColor),
        ),
      ),
      dialogTheme: DialogThemeData(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: surfaceColor),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surfaceColor),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
      dividerTheme: DividerThemeData(color: lineColor, space: 1, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: mainColor),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: mainColor,
          foregroundColor: onMainColor,
          minimumSize: const Size(64, 48),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          minimumSize: const Size(48, 46),
          side: BorderSide(color: lineColor),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: textColor)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border(lineColor),
        enabledBorder: border(lineColor),
        focusedBorder: border(textColor, 1.5),
        floatingLabelStyle: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      ),
    );
  }
}

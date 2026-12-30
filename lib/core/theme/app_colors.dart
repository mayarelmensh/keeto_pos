import 'package:flutter/material.dart';

/// Every color in the app. Change a value here and it changes everywhere.
/// The neutral colors are getters: (dark theme : light theme).
bool isDarkTheme = false;

const mainColor = Color(0xFFFFD700); // brand yellow: buttons, selection
const onMainColor = Color(0xFF1F1D17); // text and icons on the yellow
Color get textColor => isDarkTheme ? const Color(0xFFF2F1EC) : const Color(0xFF1F1D17);
Color get mutedColor => isDarkTheme ? const Color(0xFFA8A49A) : const Color(0xFF77736A); // secondary text
Color get surfaceColor => isDarkTheme ? const Color(0xFF23221E) : const Color(0xFFFFFFFF); // cards, dialogs, panels
Color get pageColor => isDarkTheme ? const Color(0xFF161512) : const Color(0xFFF4F4F1); // screen background
Color get lineColor => isDarkTheme ? const Color(0xFF3A3832) : const Color(0xFFE4E2DB); // borders and dividers
const dangerColor = Color(0xFFDC1E28); // errors, logout
const onDangerColor = Color(0xFFFFFFFF);
const successColor = Color(0xFF17803D);

/// A light tint of [mainColor], so it follows the brand color.
Color get softColor => Color.alphaBlend(mainColor.withAlpha(64), surfaceColor);

// Older names, so screens that were not replaced yet still compile.
Color get inkColor => textColor;
const lightMainColor = dangerColor;
const softYellow = Color(0xFFFFF6BF);
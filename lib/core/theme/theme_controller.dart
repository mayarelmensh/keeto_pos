import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';

/// true: dark theme.
final appDarkTheme = ValueNotifier<bool>(false);

Future<void> loadTheme() async {
  final dark = (await SharedPreferences.getInstance()).getBool('dark_theme') ?? false;
  isDarkTheme = dark;
  appDarkTheme.value = dark;
}

Future<void> setDarkTheme(bool dark) async {
  isDarkTheme = dark;
  appDarkTheme.value = dark;
  // Screens read the colors directly, so every one of them is built again.
  void rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(rebuild);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
  await (await SharedPreferences.getInstance()).setBool('dark_theme', dark);
}

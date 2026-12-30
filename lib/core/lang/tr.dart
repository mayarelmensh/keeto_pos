import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The chosen app language; null follows the device.
final appLocale = ValueNotifier<Locale?>(null);

Future<void> loadLocale() async {
  final code = (await SharedPreferences.getInstance()).getString('lang');
  if (code != null) appLocale.value = Locale(code);
}

Future<void> setLocale(String code) async {
  appLocale.value = Locale(code);
  await (await SharedPreferences.getInstance()).setString('lang', code);
}

extension Tr on BuildContext {
  String get lang => Localizations.localeOf(this).languageCode;
  String tr(String ar, String en) => lang == 'ar' ? ar : en;
}

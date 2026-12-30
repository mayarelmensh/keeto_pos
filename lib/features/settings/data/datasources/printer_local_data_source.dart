import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../entities/printer_settings.dart';

class PrinterLocalDataSource {
  const PrinterLocalDataSource();

  /// [prefix] tells the two printers apart.
  Future<PrinterSettings> load([String prefix = 'printer']) async {
    final prefs = await SharedPreferences.getInstance();
    return PrinterSettings(
      ip: prefs.getString('${prefix}_ip') ?? '',
      port: prefs.getInt('${prefix}_port') ?? 9100,
    );
  }

  Future<void> save(PrinterSettings printer, [String prefix = 'printer']) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${prefix}_ip', printer.ip);
    await prefs.setInt('${prefix}_port', printer.port);
  }

  /// IPs typed on this device for the admin's printers, by printer id. Each
  /// keeps the admin address it replaced.
  Future<Map<String, dynamic>> loadOverrides() async {
    final text = (await SharedPreferences.getInstance()).getString('printer_overrides');
    return text == null ? {} : jsonDecode(text) as Map<String, dynamic>;
  }

  Future<void> saveOverrides(Map<String, dynamic> overrides) async =>
      (await SharedPreferences.getInstance()).setString('printer_overrides', jsonEncode(overrides));

  Future<bool> loadKeepConnected() async =>
      (await SharedPreferences.getInstance()).getBool('printer_keep_connected') ?? true;

  Future<void> saveKeepConnected(bool value) async =>
      (await SharedPreferences.getInstance()).setBool('printer_keep_connected', value);
}

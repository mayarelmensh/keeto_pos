import 'package:shared_preferences/shared_preferences.dart';

/// The network printer of this device.
class PrinterSettings {
  const PrinterSettings({this.ip = '', this.port = 9100});
  final String ip;
  final int port;

  static Future<PrinterSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PrinterSettings(
      ip: prefs.getString('printer_ip') ?? '',
      port: prefs.getInt('printer_port') ?? 9100,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('printer_ip', ip);
    await prefs.setInt('printer_port', port);
  }
}

/// The network printer of this device.
class PrinterSettings {
  const PrinterSettings({this.ip = '', this.port = 9100});

  final String ip;
  final int port;

  /// The typed values, or null if they are not valid.
  static PrinterSettings? tryParse(String ip, String port) {
    final number = int.tryParse(port.trim());
    if (ip.trim().isEmpty || number == null || number < 1 || number > 65535) return null;
    return PrinterSettings(ip: ip.trim(), port: number);
  }
}

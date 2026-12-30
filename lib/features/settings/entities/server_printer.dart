import 'printer_settings.dart';

/// A printer the admin added for the branch (bootstrap `printers`).
class ServerPrinter {
  const ServerPrinter({
    required this.id,
    required this.name,
    required this.type,
    required this.role,
    this.ip = '',
    this.port = 9100,
  });

  factory ServerPrinter.fromJson(dynamic j) => ServerPrinter(
        id: '${j['id']}',
        name: '${j['name']}',
        type: '${j['type']}',
        role: '${j['role']}',
        ip: j['ip']?.toString() ?? '',
        port: (j['port'] as num?)?.toInt() ?? 9100,
      );

  /// type is network or usb; role is kitchen, receipt or all.
  final String id, name, type, role, ip;
  final int port;

  bool get isUsb => type == 'usb';

  /// Kitchen and void tickets are the kitchen's; the rest is the cashier's.
  bool takes(String jobType) =>
      role == 'all' || role == (jobType == 'kitchen' || jobType == 'void' ? 'kitchen' : 'receipt');

  PrinterSettings get address => PrinterSettings(ip: ip, port: port);

  ServerPrinter at(PrinterSettings address) =>
      ServerPrinter(id: id, name: name, type: type, role: role, ip: address.ip, port: address.port);
}

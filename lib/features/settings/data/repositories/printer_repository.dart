import 'dart:io';

import '../../entities/printer_settings.dart';
import '../datasources/printer_local_data_source.dart';

class PrinterRepository {
  const PrinterRepository(this._local);
  final PrinterLocalDataSource _local;

  Future<PrinterSettings> load() => _local.load();

  Future<void> save(PrinterSettings printer) => _local.save(printer);

  /// Empty when the kitchen uses the cashier's printer.
  Future<PrinterSettings> loadKitchen() => _local.load('kitchen_printer');

  Future<void> saveKitchen(PrinterSettings printer) => _local.save(printer, 'kitchen_printer');

  Future<Map<String, dynamic>> loadOverrides() => _local.loadOverrides();

  Future<void> saveOverrides(Map<String, dynamic> overrides) => _local.saveOverrides(overrides);

  Future<bool> loadKeepConnected() => _local.loadKeepConnected();

  Future<void> saveKeepConnected(bool value) => _local.saveKeepConnected(value);

  Future<bool> isReachable(PrinterSettings printer) async {
    try {
      final socket = await Socket.connect(printer.ip, printer.port, timeout: const Duration(seconds: 3));
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}

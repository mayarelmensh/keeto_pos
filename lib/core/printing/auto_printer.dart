import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../features/settings/data/repositories/printer_repository.dart';
import '../../features/settings/entities/printer_settings.dart';
import '../../features/settings/entities/server_printer.dart';
import '../lang/tr.dart';
import 'network_printing.dart';

/// Where printing problems are shown, whichever screen is open.
final printMessenger = GlobalKey<ScaffoldMessengerState>();

/// Where one paper goes: a network address, or a USB printer by its name.
class PrintTarget {
  const PrintTarget.network(PrinterSettings this.network) : usb = null;
  const PrintTarget.usb(String this.usb) : network = null;

  final PrinterSettings? network;
  final String? usb;

  String get label => usb ?? network!.ip;
}

/// Prints every print job the server answers with, on the printer the server
/// names, and keeps the branch's network printers connected.
class AutoPrinter {
  AutoPrinter({
    required this.settings,
    required this.download,
    this.convert = pdfToEscPos,
    NetworkPrinting? network,
  }) : network = network ?? NetworkPrinting();

  final PrinterRepository settings;

  /// The server's PDF of one paper.
  final Future<Uint8List> Function(String pdfUrl) download;

  /// The PDF as the bytes a network printer takes.
  final Future<List<int>> Function(Uint8List pdf) convert;
  final NetworkPrinting network;

  /// The admin's printers, with the IPs typed on this device applied.
  final printers = ValueNotifier<List<ServerPrinter>>(const []);
  List<dynamic> _json = const [];

  /// The server's printerId wins. Without one the app chooses: the printer
  /// typed on this device, else the first of the branch with the right role.
  static PrintTarget? targetFor(
    String type,
    String? printerId, {
    required List<ServerPrinter> server,
    required PrinterSettings cashier,
    required PrinterSettings kitchen,
  }) {
    PrintTarget? of(ServerPrinter p) => p.isUsb
        ? PrintTarget.usb(p.name)
        : (p.ip.isEmpty ? null : PrintTarget.network(p.address));
    for (final p in server) {
      if (p.id == printerId) return of(p);
    }
    final forKitchen = type == 'kitchen' || type == 'void';
    final own = forKitchen ? kitchen : cashier;
    if (own.ip.isNotEmpty) return PrintTarget.network(own);
    // A printer of exactly this role before one that prints everything.
    final fits = [
      ...server.where((p) => p.takes(type) && p.role != 'all'),
      ...server.where((p) => p.role == 'all'),
    ];
    for (final p in fits) {
      final target = of(p);
      if (target != null) return target;
    }
    // One typed printer does everything.
    return forKitchen && cashier.ip.isNotEmpty ? PrintTarget.network(cashier) : null;
  }

  Future<PrintTarget?> target(String type, String? printerId) async => targetFor(type, printerId,
      server: printers.value, cashier: await settings.load(), kitchen: await settings.loadKitchen());

  /// The `printers` of a /bootstrap answer. Connects to the new and changed
  /// ones and says so when the admin changed an address.
  Future<void> updatePrinters(List<dynamic> json) async {
    _json = json;
    final overrides = await settings.loadOverrides();
    final before = {for (final p in printers.value) p.id: p};
    var stale = false;
    final list = <ServerPrinter>[];
    for (final entry in json) {
      var printer = ServerPrinter.fromJson(entry);
      final override = overrides[printer.id];
      if (override is Map) {
        if (override['server'] == NetworkPrinting.keyOf(printer.address)) {
          printer = printer.at(PrinterSettings(ip: '${override['ip']}', port: override['port'] as int));
        } else {
          // The admin has set a new address since: theirs is the newer one.
          overrides.remove(printer.id);
          stale = true;
        }
      }
      list.add(printer);
    }
    if (stale) await settings.saveOverrides(overrides);
    printers.value = list;

    network.keepConnected = await settings.loadKeepConnected();
    final wanted = [for (final p in list) if (!p.isUsb && p.ip.isNotEmpty) p];
    await network.retain(network.keepConnected ? {for (final p in wanted) NetworkPrinting.keyOf(p.address)} : {});
    for (final p in wanted) {
      final old = before[p.id];
      final changed = old != null && NetworkPrinting.keyOf(old.address) != NetworkPrinting.keyOf(p.address);
      if (changed) {
        _say((context) => '${context.tr('الـ IP اتغير للطابعة', 'Printer IP changed')} ${p.name}: ${p.ip}');
      }
      final key = NetworkPrinting.keyOf(p.address);
      if (!network.keepConnected || network.connected.value.contains(key)) continue;
      try {
        await network.connect(p.address);
      } catch (_) {
        // Only for a new address: the setup is reloaded often.
        if (old == null || changed) _say((context) => _unreachable(context, p.name, p.ip));
      }
    }
  }

  /// An IP the cashier typed for one of the admin's printers. Connects to it.
  Future<bool> setAddress(ServerPrinter printer, PrinterSettings address) async {
    final original = _json.firstWhere((j) => '${j['id']}' == printer.id);
    final overrides = await settings.loadOverrides();
    overrides[printer.id] = {
      'ip': address.ip,
      'port': address.port,
      'server': NetworkPrinting.keyOf(ServerPrinter.fromJson(original).address),
    };
    await settings.saveOverrides(overrides);
    await updatePrinters(_json);
    return connect(printer.at(address));
  }

  Future<bool> connect(ServerPrinter printer) async {
    try {
      await network.connect(printer.address);
      if (!network.keepConnected) await network.retain({});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> setKeepConnected(bool value) async {
    await settings.saveKeepConnected(value);
    await updatePrinters(_json);
  }

  /// [jobs] are the server's printJobs. Returns how many were sent somewhere.
  Future<int> printJobs(List<dynamic> jobs) async {
    final sending = <Future<void>>[];
    for (final job in jobs) {
      final url = job is Map ? job['pdfUrl']?.toString() : null;
      if (url == null) continue;
      final printer = await target('${job['type']}', job['printerId']?.toString());
      if (printer == null) continue;
      final copies = (job['copies'] as num?)?.toInt() ?? 1;
      sending.add(_print(printer, url, copies).then((_) {}, onError: (Object e) => _failed(printer, e, job)));
    }
    await Future.wait(sending);
    return sending.length;
  }

  Future<void> _print(PrintTarget printer, String url, int copies) async {
    final pdf = await download(url);
    if (printer.usb != null) {
      // Only desktop systems can print to an installed printer without asking.
      if (!(await Printing.info()).canListPrinters) throw 'USB printing is not supported on this device';
      final installed = (await Printing.listPrinters()).where((p) => p.name == printer.usb);
      if (installed.isEmpty) throw 'The printer is not installed on this device';
      for (var i = 0; i < copies; i++) {
        await Printing.directPrintPdf(printer: installed.first, onLayout: (_) async => pdf);
      }
      return;
    }
    final bytes = await convert(pdf);
    for (var i = 0; i < copies; i++) {
      await network.send(printer.network!, bytes);
    }
  }

  String _unreachable(BuildContext context, String name, String ip) =>
      '${context.tr('مش عارف أوصل للطابعة', 'Cannot reach printer')} $name ($ip). '
      '${context.tr('اتأكد من الـ IP في الإعدادات', 'Check its IP in Settings')}';

  void _say(String Function(BuildContext context) message) {
    final state = printMessenger.currentState;
    state?.showSnackBar(SnackBar(content: Text(message(state.context)), duration: const Duration(seconds: 8)));
  }

  void _failed(PrintTarget printer, Object error, dynamic job) {
    final state = printMessenger.currentState;
    if (state == null) return;
    state.showSnackBar(SnackBar(
        content: Text('${state.context.tr('الطباعة منجحتش على', 'Printing failed on')} ${printer.label}: $error'),
        duration: const Duration(seconds: 15),
        action: SnackBarAction(label: state.context.tr('حاول تاني', 'Retry'), onPressed: () => printJobs([job]))));
  }
}

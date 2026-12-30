import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/printing/auto_printer.dart';
import 'package:keeto_poss/core/printing/network_printing.dart';
import 'package:keeto_poss/features/settings/data/datasources/printer_local_data_source.dart';
import 'package:keeto_poss/features/settings/data/repositories/printer_repository.dart';
import 'package:keeto_poss/features/settings/entities/printer_settings.dart';
import 'package:keeto_poss/features/settings/entities/server_printer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A printer that keeps what each connection sent.
Future<(ServerSocket, List<List<int>>)> _printer() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final papers = <List<int>>[];
  server.listen((socket) async {
    final bytes = <int>[];
    await socket.forEach(bytes.addAll);
    papers.add(bytes);
    await socket.close();
  });
  return (server, papers);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('black pixels become set bits', () {
    final rgba = Uint8List.fromList([0, 0, 0, 255, 255, 255, 255, 255]);
    expect(rasterCommands(rgba, 2, 1), [0x1D, 0x76, 0x30, 0, 1, 0, 1, 0, 0x80]);
  });

  test('receipts and kitchen tickets go to their own printers, copies included', () async {
    final (cashier, cashierPapers) = await _printer();
    final (kitchen, kitchenPapers) = await _printer();
    SharedPreferences.setMockInitialValues({});
    const settings = PrinterRepository(PrinterLocalDataSource());
    await settings.save(PrinterSettings(ip: '127.0.0.1', port: cashier.port));
    await settings.saveKitchen(PrinterSettings(ip: '127.0.0.1', port: kitchen.port));

    final sent = await AutoPrinter(
        settings: settings,
        download: (url) async => Uint8List.fromList(url.codeUnits),
        convert: (pdf) async => pdf.toList()).printJobs([
      {'type': 'receipt', 'pdfUrl': 'r', 'copies': 1},
      {'type': 'kitchen', 'pdfUrl': 'k', 'copies': 2},
      {'type': 'report'},
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(sent, 2);
    expect(cashierPapers, ['r'.codeUnits]);
    expect(kitchenPapers, ['k'.codeUnits, 'k'.codeUnits]);
    await cashier.close();
    await kitchen.close();
  });

  const empty = PrinterSettings();
  const server = [
    ServerPrinter(id: 'p1', name: 'Kitchen', type: 'network', role: 'kitchen', ip: '10.0.0.1'),
    ServerPrinter(id: 'p2', name: 'Desk', type: 'network', role: 'receipt', ip: '10.0.0.2'),
    ServerPrinter(id: 'p3', name: 'Any', type: 'network', role: 'all', ip: '10.0.0.3'),
  ];

  test('the server names the printer; without one the app picks by role', () {
    String? to(String type, String? id, {PrinterSettings cashier = empty}) =>
        AutoPrinter.targetFor(type, id, server: server, cashier: cashier, kitchen: empty)?.label;
    expect(to('receipt', 'p3'), '10.0.0.3');
    expect(to('receipt', null), '10.0.0.2');
    expect(to('void', null), '10.0.0.1');
    expect(to('receipt', null, cashier: const PrinterSettings(ip: '10.0.0.9')), '10.0.0.9');
  });

  test('keeps the branch printers connected and takes a typed IP until the admin changes it', () async {
    final (printer, papers) = await _printer();
    SharedPreferences.setMockInitialValues({});
    const settings = PrinterRepository(PrinterLocalDataSource());
    final auto = AutoPrinter(settings: settings, download: (url) async => Uint8List(0));
    final fromAdmin = {'id': 'p1', 'name': 'K', 'type': 'network', 'role': 'all', 'ip': '127.0.0.1', 'port': printer.port};

    await auto.updatePrinters([fromAdmin]);
    expect(auto.network.connected.value, {'127.0.0.1:${printer.port}'});

    await auto.network.send(auto.printers.value.single.address, [1]);
    await auto.network.send(auto.printers.value.single.address, [2]);

    final (other, _) = await _printer();
    expect(await auto.setAddress(auto.printers.value.single, PrinterSettings(ip: '127.0.0.1', port: other.port)), isTrue);
    expect(auto.printers.value.single.port, other.port);
    expect(auto.network.connected.value, {'127.0.0.1:${other.port}'});
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(papers.where((p) => p.isNotEmpty), [[1], [2]]);

    await auto.updatePrinters([{...fromAdmin, 'port': printer.port + 0, 'ip': '127.0.0.2'}]);
    expect(auto.printers.value.single.ip, '127.0.0.2');

    await auto.network.retain({});
    await printer.close();
    await other.close();
  });
}

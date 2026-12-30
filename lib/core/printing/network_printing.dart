import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:printing/printing.dart';

import '../../features/settings/entities/printer_settings.dart';

/// Dots across the printable part of 80 mm paper.
const _width = 576;

/// One page of pixels as ESC/POS raster commands. [rgba] is [width] × [height].
/// Sent in bands, as printers have small buffers.
List<int> rasterCommands(Uint8List rgba, int width, int height) {
  final bytesPerRow = (width + 7) ~/ 8;
  final out = <int>[];
  for (var top = 0; top < height; top += 128) {
    final rows = height - top < 128 ? height - top : 128;
    out.addAll([0x1D, 0x76, 0x30, 0, bytesPerRow & 0xFF, bytesPerRow >> 8, rows, 0]);
    final band = Uint8List(bytesPerRow * rows);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < width; x++) {
        final i = ((top + y) * width + x) * 4;
        final alpha = rgba[i + 3];
        // Transparent is paper.
        final light = (rgba[i] * 299 + rgba[i + 1] * 587 + rgba[i + 2] * 114) ~/ 1000;
        if (alpha > 127 && light < 160) band[y * bytesPerRow + (x >> 3)] |= 0x80 >> (x & 7);
      }
    }
    out.addAll(band);
  }
  return out;
}

/// One page as printer commands, scaled to the paper. Heavy pixel work, so it
/// runs away from the screen's thread.
List<int> _pageCommands(({Uint8List rgba, int width, int height}) page) {
  var picture = img.Image.fromBytes(
      width: page.width, height: page.height, bytes: page.rgba.buffer, bytesOffset: page.rgba.offsetInBytes,
      numChannels: 4);
  if (picture.width > _width) {
    picture = img.copyResize(picture, width: _width, interpolation: img.Interpolation.average);
  }
  return rasterCommands(picture.getBytes(order: img.ChannelOrder.rgba), picture.width, picture.height);
}

/// The server's PDF as the bytes a thermal printer prints, ending with a cut.
/// The paper goes as a picture, so Arabic prints as designed.
Future<List<int>> pdfToEscPos(Uint8List pdf) async {
  final out = <int>[0x1B, 0x40];
  await for (final page in Printing.raster(pdf, dpi: 203)) {
    out.addAll(await compute(_pageCommands, (rgba: page.pixels, width: page.width, height: page.height)));
  }
  return out..addAll([0x0A, 0x0A, 0x0A, 0x1D, 0x56, 0x42, 0x00]);
}

/// Sends to network printers over a socket. Papers for one printer go one after
/// the other (it takes one connection at a time); different printers print
/// together.
///
/// With [keepConnected] the connection stays open between papers. Each paper
/// still opens a fresh one first: a held socket can be dead without knowing it,
/// and a ticket written into it would be lost.
class NetworkPrinting {
  bool keepConnected = false;

  final _queues = <String, Future<void>>{};
  final _held = <String, Socket>{};

  /// "ip:port" of the printers connected now.
  final connected = ValueNotifier<Set<String>>(const {});

  static String keyOf(PrinterSettings printer) => '${printer.ip}:${printer.port}';

  Future<void> send(PrinterSettings printer, List<int> bytes) => _queued(printer, () async {
        final socket = await _open(printer);
        socket.add(bytes);
        await socket.flush();
        if (!keepConnected) await _drop(keyOf(printer));
      });

  Future<void> connect(PrinterSettings printer) => _queued(printer, () => _open(printer));

  /// Closes the connections to addresses that are no longer in use.
  Future<void> retain(Set<String> keys) =>
      Future.wait([for (final key in _held.keys.toList()) if (!keys.contains(key)) _drop(key)]);

  Future<void> _queued(PrinterSettings printer, Future<void> Function() action) {
    final key = keyOf(printer);
    final next = (_queues[key] ?? Future<void>.value()).then((_) => action());
    // A failed paper must not stop the ones waiting behind it.
    _queues[key] = next.catchError((Object _) {});
    return next;
  }

  Future<Socket> _open(PrinterSettings printer) async {
    final key = keyOf(printer);
    final wasHeld = _held.containsKey(key);
    await _drop(key);
    Future<Socket> dial() => Socket.connect(printer.ip, printer.port, timeout: const Duration(seconds: 5));
    Socket socket;
    try {
      socket = await dial();
    } on SocketException {
      if (!wasHeld) rethrow;
      // Some printers need a moment after a connection closes.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      socket = await dial();
    }
    _held[key] = socket;
    void lost() {
      if (identical(_held[key], socket)) {
        _held.remove(key);
        socket.destroy();
        connected.value = {..._held.keys};
      }
    }

    socket.listen((_) {}, onError: (Object _) => lost(), onDone: lost, cancelOnError: true);
    socket.done.then((_) {}, onError: (Object _) => lost());
    connected.value = {..._held.keys};
    return socket;
  }

  Future<void> _drop(String key) async {
    final socket = _held.remove(key);
    if (socket == null) return;
    connected.value = {..._held.keys};
    try {
      await socket.close().timeout(const Duration(seconds: 10));
    } finally {
      socket.destroy();
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/realtime/realtime_service.dart';
import 'package:keeto_poss/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Speaks just enough Socket.IO v4 to take a connection and send one event.
/// The token `good` is accepted, anything else is refused.
Future<HttpServer> _server(List<String> seen) async {
  final server = await HttpServer.bind('127.0.0.1', 0);
  server.listen((request) async {
    seen.add(request.uri.toString());
    final socket = await WebSocketTransformer.upgrade(request);
    socket.add('0${jsonEncode({'sid': 's', 'upgrades': <String>[], 'pingInterval': 25000, 'pingTimeout': 20000})}');
    socket.listen((message) {
      if (message is! String || !message.startsWith('40')) return;
      seen.add(message);
      if (message.contains('good')) {
        socket.add('40{"sid":"n"}');
        socket.add('42${jsonEncode(['order.updated', {'id': 'o1', 'status': 'ready'}])}');
      } else {
        socket.add('44{"message":"Authentication error: invalid token"}');
      }
    });
  });
  return server;
}

void main() {
  Future<List<RealtimeEvent>> run(String token, int count, List<String> seen) async {
    SharedPreferences.setMockInitialValues({'token': token});
    final server = await _server(seen);
    final service = RealtimeService(TokenStorage(), url: 'http://127.0.0.1:${server.port}');
    final events = service.events.take(count).toList();
    final ticket = service.connect();
    final result = await events.timeout(const Duration(seconds: 10));
    service.disconnect(ticket);
    await server.close(force: true);
    return result;
  }

  test('sends the token in auth and delivers events', () async {
    final seen = <String>[];
    final events = await run('good', 2, seen);
    expect(seen.first, startsWith('/socket.io/?EIO=4'));
    expect(seen[1], '40{"token":"good"}');
    expect(events.map((e) => e.name), [RealtimeService.connected, 'order.updated']);
    expect(events.last.data['id'], 'o1');
  });

  test('a refused token is reported', () async {
    final events = await run('expired', 1, []);
    expect(events.single.name, RealtimeService.authFailed);
  });
}

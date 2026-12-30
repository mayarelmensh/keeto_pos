import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../network/api_constants.dart';
import '../network/logging_interceptor.dart';
import '../storage/token_storage.dart';

class RealtimeEvent {
  const RealtimeEvent(this.name, [this.data = const {}]);

  final String name;
  final Map<dynamic, dynamic> data;
}

/// The POS socket (contract 4.2). The server puts the terminal in its rooms
/// from the token, so nothing is sent: events are only listened to.
class RealtimeService {
  RealtimeService(this._tokens, {String? url}) : _url = url ?? Uri.parse(ApiConstants.baseUrl).origin;

  /// Fired at every connect: events sent while offline are not repeated.
  static const connected = 'connect';

  /// The server refused the token; only a new login helps.
  static const authFailed = 'auth_failed';

  static const serverEvents = [
    'shift.ended',
    'cart.updated',
    'order.created',
    'order.updated',
    'order.assigned',
    'table.updated',
    'menu.updated',
    'bootstrap.updated',
    'session.closed',
  ];

  final TokenStorage _tokens;
  final String _url;
  final _events = StreamController<RealtimeEvent>.broadcast();
  io.Socket? _socket;
  int _ticket = 0;

  Stream<RealtimeEvent> get events => _events.stream;

  /// Returns the ticket that [disconnect] takes, so a screen that is closing
  /// late can't cut the connection of the one that replaced it.
  int connect() {
    final ticket = ++_ticket;
    _open(ticket);
    return ticket;
  }

  void disconnect(int ticket) {
    if (ticket != _ticket) return;
    _ticket++;
    _close();
  }

  Future<void> _open(int ticket) async {
    final token = await _tokens.read();
    if (token == null || ticket != _ticket) return;
    _close();
    final socket = io.io(
      _url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          // Otherwise a socket of the last login is reused, with its token.
          .enableForceNew()
          .disableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );
    socket.onConnect((_) {
      apiLog('SOCKET connected');
      _events.add(const RealtimeEvent(connected));
    });
    socket.onConnectError((error) {
      apiLog('SOCKET connect_error: $error');
      if ('$error'.contains('Authentication error')) _events.add(const RealtimeEvent(authFailed));
    });
    socket.onDisconnect((reason) {
      apiLog('SOCKET disconnected: $reason');
      // The client retries by itself, except when the server cut it.
      if (reason == 'io server disconnect') socket.connect();
    });
    for (final name in serverEvents) {
      socket.on(name, (data) {
        apiLog('SOCKET $name: $data');
        _events.add(RealtimeEvent(name, data is Map ? data : const {}));
      });
    }
    _socket = socket..connect();
  }

  void _close() {
    _socket?.dispose();
    _socket = null;
  }
}

import '../../../../core/network/api_client.dart';

class CartRemoteDataSource {
  const CartRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> currentSessions() => _api.get('/sessions/current');

  Future<dynamic> bootstrap() => _api.get('/bootstrap');

  Future<dynamic> create(Map<String, dynamic> body) => _api.post('/carts', body: body);

  Future<dynamic> update(String id, Map<String, dynamic> body) => _api.put('/carts/$id', body: body);

  Future<dynamic> open(String id) => _api.get('/carts/$id');

  // Carts in the kitchen are listed too, so more than the default 20.
  Future<dynamic> held() => _api.get('/carts/held', queryParameters: {'limit': 100});

  Future<void> hold(String id, String label) => _api.post('/carts/$id/hold', body: {'holdLabel': label});

  Future<dynamic> printCheck(String id) => _api.post('/carts/$id/print-check');

  Future<dynamic> abandon(String id, String reason) => _api.delete('/carts/$id', body: {'reason': reason});

  Future<dynamic> sendToKitchen(String id) => _api.post('/orders/$id/send-to-kitchen');

  Future<void> markReady(String id) => _api.patch('/orders/$id/status', body: {'status': 'ready'});

  Future<dynamic> checkout(String id, Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/carts/$id/checkout', body: body, headers: headers);
}

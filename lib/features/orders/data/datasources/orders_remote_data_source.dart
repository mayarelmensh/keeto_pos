import '../../../../core/network/api_client.dart';

class OrdersRemoteDataSource {
  const OrdersRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> list(Map<String, dynamic> query) => _api.get('/orders', queryParameters: query);

  Future<dynamic> details(String id) => _api.get('/orders/$id');

  Future<dynamic> bootstrap() => _api.get('/bootstrap');

  Future<dynamic> setStatus(String id, String status) => _api.patch('/orders/$id/status', body: {'status': status});

  Future<dynamic> assign(String id, String driverId) =>
      _api.post('/orders/$id/assign', body: {'deliveryManId': driverId});

  Future<dynamic> collectCash(String id, Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/orders/$id/collect-cash', body: body, headers: headers);

  Future<dynamic> cancel(String id, String reason) => _api.post('/orders/$id/cancel', body: {'reason': reason});

  Future<dynamic> print(String id, String type) => _api.get('/orders/$id/print', queryParameters: {'type': type});

  Future<dynamic> refund(String id, Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/orders/$id/refund', body: body, headers: headers);
}

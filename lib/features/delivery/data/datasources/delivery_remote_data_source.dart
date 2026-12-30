import '../../../../core/network/api_client.dart';

class DeliveryRemoteDataSource {
  const DeliveryRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> search(Map<String, dynamic> query) => _api.get('/customers', queryParameters: query);

  Future<dynamic> customer(String id) => _api.get('/customers/$id');

  Future<dynamic> create(Map<String, dynamic> body) => _api.post('/customers', body: body);

  Future<dynamic> update(String id, Map<String, dynamic> body) => _api.put('/customers/$id', body: body);

  Future<dynamic> zones() => _api.get('/delivery/zones');

  Future<dynamic> quote(String addressId) => _api.post('/delivery/quote', body: {'addressId': addressId});

  Future<dynamic> drivers() => _api.get('/delivery-men');

  Future<dynamic> driversCash(Map<String, dynamic> query) =>
      _api.get('/delivery-men/collect-cash', queryParameters: query);

  Future<dynamic> collectMany(Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/delivery-men/collect-cash', body: body, headers: headers);

  Future<dynamic> assignMany(Map<String, dynamic> body) => _api.post('/delivery-men/assign-orders', body: body);

  Future<dynamic> orders(Map<String, dynamic> query) => _api.get('/orders', queryParameters: query);
}

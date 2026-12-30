import '../../../../core/network/api_client.dart';

class DineInRemoteDataSource {
  const DineInRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> tables() => _api.get('/tables');

  Future<dynamic> bootstrap() => _api.get('/bootstrap');

  Future<dynamic> order(String id) => _api.get('/orders/$id');

  Future<dynamic> open(Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/orders', body: body, headers: headers);

  Future<dynamic> addItems(String id, Map<String, dynamic> body) => _api.post('/orders/$id/items', body: body);

  Future<dynamic> changeItem(String id, String itemId, Map<String, dynamic> body) =>
      _api.patch('/orders/$id/items/$itemId', body: body);

  Future<dynamic> voidItem(String id, String itemId, Map<String, dynamic> body) =>
      _api.post('/orders/$id/items/$itemId/void', body: body);

  Future<dynamic> send(String id) => _api.post('/orders/$id/send-to-kitchen');

  Future<dynamic> printCheck(String id) => _api.post('/orders/$id/print-check', body: {'checkId': null});

  Future<dynamic> split(String id, Map<String, dynamic> body) => _api.post('/orders/$id/split', body: body);

  Future<dynamic> pay(String id, Map<String, dynamic> body, Map<String, String> headers) =>
      _api.post('/orders/$id/payments', body: body, headers: headers);

  Future<dynamic> move(String id, String tableId) => _api.post('/orders/$id/move-table', body: {'toTableId': tableId});

  Future<dynamic> release(String id, String tableId) =>
      _api.post('/orders/$id/release-table', body: {'tableId': tableId});

  Future<dynamic> merge(String id, List<String> sources) =>
      _api.post('/orders/$id/merge', body: {'sourceOrderIds': sources});

  Future<dynamic> cancel(String id, String reason) => _api.post('/orders/$id/cancel', body: {'reason': reason});
}

import '../../../../core/network/api_client.dart';

class SessionRemoteDataSource {
  const SessionRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> openSessions() => _api.get('/sessions/current');

  Future<dynamic> summary(String id) => _api.get('/sessions/$id/summary');

  Future<dynamic> closeSession(String id, Map<String, dynamic> body) => _api.post('/sessions/$id/close', body: body);

  Future<dynamic> closeShift() => _api.post('/shifts/close');

  Future<void> cashMovement(String id, Map<String, dynamic> body) =>
      _api.post('/sessions/$id/cash-movements', body: body);

  Future<dynamic> day(String? date) =>
      _api.get('/reports/day', queryParameters: {if (date != null) 'date': date});
}

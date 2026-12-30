import '../../../../core/network/api_client.dart';

class ShiftRemoteDataSource {
  const ShiftRemoteDataSource(this._api);
  final ApiClient _api;

  Future<dynamic> bootstrap() => _api.get('/bootstrap');

  Future<dynamic> profile() => _api.get('/auth/profile');

  Future<void> continueShift() => _api.post('/shifts/continue');

  Future<dynamic> currentSessions() => _api.get('/sessions/current');

  Future<void> startShift(Map<String, dynamic> body) => _api.post('/shifts/start', body: body);

  Future<void> openSession(Map<String, dynamic> body) => _api.post('/sessions/open', body: body);
}

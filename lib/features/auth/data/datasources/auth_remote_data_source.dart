import '../../../../core/network/api_client.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> login(String identifier, String password, [String? fcmToken]) async =>
      await _api.post('/auth/login', body: {
        'identifier': identifier,
        'password': password,
        if (fcmToken != null) 'fcmToken': fcmToken,
      }) as Map<String, dynamic>;

  Future<Map<String, dynamic>> profile() async => await _api.get('/auth/profile') as Map<String, dynamic>;

  Future<dynamic> logout() => _api.post('/auth/logout');
}

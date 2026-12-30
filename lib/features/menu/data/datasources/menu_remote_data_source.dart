import '../../../../core/network/api_client.dart';

class MenuRemoteDataSource {
  const MenuRemoteDataSource(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> menu({required String orderType, required String lang}) async =>
      await _api.get('/menu?orderType=$orderType&lang=$lang')
          as Map<String, dynamic>;
}

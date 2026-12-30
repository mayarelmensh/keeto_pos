import '../../../../core/error/exceptions.dart';
import '../../../../core/network/guard.dart';
import '../../../../core/storage/token_storage.dart';
import '../../entities/auth_session.dart';
import '../../entities/profile.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_models.dart';

class AuthRepository {
  const AuthRepository(this._remote, this._tokens, {this.fcmToken});

  /// The device's push token, where notifications are set up.
  final Future<String?> Function()? fcmToken;
  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  Future<AuthSession> login(String identifier, String password) => guard(() async {
        final data = await _remote.login(identifier, password, await fcmToken?.call());
        await _tokens.save(data['token'] as String);
        return AuthSessionModel.fromJson(data);
      });

  Future<Profile> profile() => guard(() async => ProfileModel.fromJson(await _remote.profile()));

  /// Returns the report of the shift the server closed, if there was one.
  Future<Map<String, dynamic>?> logout() => guard(() async {
        final data = await _remote.logout();
        await _tokens.clear();
        final shift = data is Map ? data['shift'] : null;
        return shift is Map<String, dynamic> ? shift : null;
      });

  /// Drops a token the server no longer takes.
  Future<void> forget() => _tokens.clear();

  Future<bool?> restore() async {
    if (await _tokens.read() == null) return null;
    try {
      final data = await _remote.profile();
      return data['shift'] != null;
    } on ApiException {
      return null;
    }
  }
}

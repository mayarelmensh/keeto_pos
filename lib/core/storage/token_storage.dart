import 'package:shared_preferences/shared_preferences.dart';
import '../network/logging_interceptor.dart';

/// Uses the 'token' key that the ported screens read.
class TokenStorage {
  Future<String?> read() async {
    final token = (await SharedPreferences.getInstance()).getString('token');
    apiLog('STORED TOKEN (read): $token');
    return token;
  }

  Future<void> save(String token) async {
    await (await SharedPreferences.getInstance()).setString('token', token);
    apiLog('STORED TOKEN (saved): $token');
  }

  Future<void> clear() async {
    await (await SharedPreferences.getInstance()).remove('token');
    apiLog('STORED TOKEN (cleared)');
  }
}
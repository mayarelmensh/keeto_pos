import '../../entities/auth_session.dart';
import '../../entities/profile.dart';

abstract final class AuthSessionModel {
  static AuthSession fromJson(Map<String, dynamic> json) => AuthSession(
        userName: json['user']['name'] as String,
        permissions: List<String>.from(json['user']['permissions'] ?? const []),
        hasOpenShift: json['shift'] != null,
      );
}

abstract final class ProfileModel {
  static Profile fromJson(Map<String, dynamic> j) => Profile(
        name: j['user']['name'] ?? '',
        userName: j['user']['userName'],
        phone: j['user']['phone'],
        email: j['user']['email'],
        restaurant: j['restaurant']?['name'],
        branch: j['branch']?['name'],
        shiftName: j['shift']?['name'],
        shiftStartedAt: j['shift']?['startedAt'],
        permissions: j['user']['permissions'] == null ? null : List<String>.from(j['user']['permissions']),
        sessions: [
          for (final s in (j['openSessions'] as List?) ?? const [])
            ProfileSession(cashPointName: '${s['cashPointName']}', number: '${s['number']}'),
        ],
      );
}

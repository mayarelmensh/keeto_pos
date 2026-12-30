/// The result of a successful login.
class AuthSession {
  const AuthSession({required this.userName, required this.permissions, required this.hasOpenShift});

  final String userName;
  final List<String> permissions;
  final bool hasOpenShift;
}

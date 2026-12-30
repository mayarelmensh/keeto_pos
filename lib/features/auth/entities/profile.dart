class Profile {
  const Profile({
    required this.name,
    this.userName,
    this.phone,
    this.email,
    this.restaurant,
    this.branch,
    this.shiftName,
    this.shiftStartedAt,
    this.permissions,
    this.sessions = const [],
  });

  final String name;
  final String? userName, phone, email, restaurant, branch, shiftName, shiftStartedAt;
  final List<ProfileSession> sessions;

  /// The POS permissions, such as pos.order.cancel; null when not sent.
  final List<String>? permissions;
}

class ProfileSession {
  const ProfileSession({required this.cashPointName, required this.number});

  final String cashPointName, number;
}

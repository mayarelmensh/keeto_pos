/// A shift of the branch.
class Shift {
  const Shift({required this.id, required this.name, this.startTime, this.endTime, this.canStart = false, this.isDefault = false});

  final String id, name;
  final String? startTime, endTime;
  final bool canStart;

  /// The one the server starts when none is sent.
  final bool isDefault;

  String get label => startTime == null ? name : '$name  ($startTime - $endTime)';
}

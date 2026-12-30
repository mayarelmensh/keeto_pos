/// Where the cashier's open shift stands against its end time.
class ShiftStatus {
  const ShiftStatus({this.name = '', this.expectedEndAt, this.timeEnded = false, this.continued = false});

  final String name;
  final DateTime? expectedEndAt;
  final bool timeEnded;

  /// The cashier already chose to work on: they are not asked again.
  final bool continued;
}

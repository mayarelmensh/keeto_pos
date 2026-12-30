import 'cash_point.dart';
import 'shift.dart';

/// What the open shift screen needs.
class ShiftSetup {
  const ShiftSetup({this.alreadyOpen = false, this.cashPoints = const [], this.shifts = const [], this.shiftId});

  /// A session is open already, so the cashier goes straight to selling.
  final bool alreadyOpen;
  final List<CashPoint> cashPoints;
  final List<Shift> shifts;

  /// The open shift, or the one that would start now. null when none fits.
  final String? shiftId;
}

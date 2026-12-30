part of 'shift_cubit.dart';

class ShiftState {
  const ShiftState({
    this.loading = true,
    this.opened = false,
    this.cashPoints = const [],
    this.shifts = const [],
    this.shiftId,
    this.error,
  });
  final bool loading, opened;
  final List<CashPoint> cashPoints;
  final List<Shift> shifts;

  /// The open shift, or the one that would start now. null when none fits.
  final String? shiftId;
  final String? error;
}

import '../../../../core/network/guard.dart';
import '../../entities/cash_point.dart';
import '../../entities/shift.dart';
import '../../entities/shift_setup.dart';
import '../../entities/shift_status.dart';
import '../datasources/shift_remote_data_source.dart';
import '../models/shift_models.dart';

class ShiftRepository {
  const ShiftRepository(this._remote);
  final ShiftRemoteDataSource _remote;

  Future<({List<CashPoint> cashPoints, List<Shift> shifts})> setup(String lang) => guard(() async {
        final data = await _remote.bootstrap();
        return (
          cashPoints: <CashPoint>[for (final c in data['cashPoints']) CashPointModel.fromJson(c, lang)],
          shifts: <Shift>[for (final s in (data['shifts'] as List?) ?? const []) ShiftModel.fromJson(s, lang)],
        );
      });

  Future<Shift?> currentShift() => guard(() async {
        final shift = (await _remote.profile())['shift'];
        return shift == null ? null : Shift(id: shift['shiftId'], name: shift['name']);
      });

  Future<bool> hasOpenSession() =>
      guard(() async => (await _remote.currentSessions() as List).isNotEmpty);

  Future<void> startShift(String? cashPointId, String cash, [String? shiftId]) =>
      guard(() => _remote.startShift({if (shiftId != null) 'shiftId': shiftId, ..._body(cashPointId, cash)}));

  Future<void> openSession(String? cashPointId, String cash) =>
      guard(() => _remote.openSession(_body(cashPointId, cash)));

  Map<String, dynamic> _body(String? cashPointId, String cash) => {
        if (cashPointId != null) 'cashPointId': cashPointId,
        if (cash.isNotEmpty) 'openingCash': cash,
      };

  /// What the open shift screen shows.
  Future<ShiftSetup> loadSetup({required bool hasOpenShift, required String lang}) async {
    if (hasOpenShift && await hasOpenSession()) return const ShiftSetup(alreadyOpen: true);
    final branch = await setup(lang);
    var shifts = branch.shifts;
    String? shiftId;
    if (hasOpenShift) {
      final current = await currentShift();
      shiftId = current?.id;
      // The open shift may have been switched off since it started.
      if (current != null && !shifts.any((s) => s.id == current.id)) shifts = [...shifts, current];
    } else {
      for (final s in shifts) {
        if (s.canStart) shiftId = s.id;
        if (s.isDefault) {
          shiftId = s.id;
          break;
        }
      }
    }
    return ShiftSetup(cashPoints: branch.cashPoints, shifts: shifts, shiftId: shiftId);
  }

  /// Opens a drawer; starts the shift first when none is open.
  Future<void> openDrawer({required bool hasOpenShift, String? cashPointId, required String cash, String? shiftId}) =>
      hasOpenShift ? openSession(cashPointId, cash) : startShift(cashPointId, cash, shiftId);

  /// null when no shift is open.
  Future<ShiftStatus?> status() => guard(() async {
        final shift = (await _remote.profile())['shift'];
        if (shift == null) return null;
        return ShiftStatus(
          name: '${shift['name'] ?? ''}',
          expectedEndAt: DateTime.tryParse('${shift['expectedEndAt']}'),
          timeEnded: shift['timeEnded'] == true,
          continued: shift['continued'] == true,
        );
      });

  /// Keeps the same shift and sessions open; the extra time is overtime.
  Future<void> continueShift() => guard(_remote.continueShift);
}

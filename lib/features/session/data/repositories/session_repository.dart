import '../../../../core/network/guard.dart';
import '../../entities/cashier_session.dart';
import '../../entities/day_report.dart';
import '../../entities/session_report.dart';
import '../datasources/session_remote_data_source.dart';
import '../models/session_models.dart';

class SessionRepository {
  const SessionRepository(this._remote);
  final SessionRemoteDataSource _remote;

  Future<List<CashierSession>> openSessions() =>
      guard(() async => [for (final s in await _remote.openSessions() as List) CashierSessionModel.fromJson(s)]);

  Future<SessionReport> summary(String id) => guard(
        () async => SessionReportModel.fromJson(await _remote.summary(id) as Map<String, dynamic>),
      );

  Future<SessionReport> closeSession(
    String id, {
    required String countedCash,
    required bool leaveOpenOrders,
    String note = '',
  }) =>
      guard(() async => SessionReportModel.fromJson(await _remote.closeSession(id, {
            'countedCash': countedCash,
            'leaveOpenOrders': leaveOpenOrders,
            if (note.isNotEmpty) 'note': note,
          }) as Map<String, dynamic>));

  /// The shift report: sales and the cash difference.
  Future<SessionReport> closeShift() =>
      guard(() async => SessionReportModel.shift(await _remote.closeShift() as Map<String, dynamic>));

  /// Money in or out of the drawer. [type] is in or out.
  Future<void> cashMovement(String id, {required String type, required String amount, required String reason}) =>
      guard(() => _remote.cashMovement(id, {'type': type, 'amount': amount, 'reason': reason}));

  /// The Z report of a business day, today's when [date] is null.
  Future<DayReport> day([String? date]) =>
      guard(() async => SessionReportModel.day(await _remote.day(date) as Map<String, dynamic>));
}

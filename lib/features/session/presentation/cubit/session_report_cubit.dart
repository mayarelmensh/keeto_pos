import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/session_report.dart';
import '../../data/repositories/session_repository.dart';

part 'session_report_state.dart';

class SessionReportCubit extends Cubit<SessionReportState> {
  SessionReportCubit(this._repository, this.sessionId)
      : super(const SessionReportState(loading: true));
  final SessionRepository _repository;
  final String sessionId;

  Future<void> load() async {
    emit(const SessionReportState(loading: true));
    try {
      emit(SessionReportState(report: await _repository.summary(sessionId)));
    } on Failure catch (e) {
      emit(SessionReportState(error: e.message));
    }
  }

  Future<void> closeSession({required String countedCash, String note = '', bool leaveOpenOrders = false}) async {
    if (state.closing) return;
    final report = state.report;
    emit(SessionReportState(report: report, closing: true));
    try {
      final closed = await _repository.closeSession(
        sessionId,
        countedCash: countedCash,
        leaveOpenOrders: leaveOpenOrders,
        note: note,
      );
      emit(SessionReportState(report: report, closed: closed));
    } on Failure catch (e) {
      emit(SessionReportState(
        report: report,
        error: e.message,
        hasOpenOrders: e is ServerFailure && e.reason == 'OPEN_ORDERS_EXIST',
      ));
    }
  }
}

part of 'sessions_cubit.dart';

class SessionsState {
  const SessionsState({this.loading = true, this.sessions = const [], this.error});
  final bool loading;
  final List<CashierSession> sessions;
  final String? error;
}

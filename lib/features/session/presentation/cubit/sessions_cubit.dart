import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/cashier_session.dart';
import '../../data/repositories/session_repository.dart';

part 'sessions_state.dart';

class SessionsCubit extends Cubit<SessionsState> {
  SessionsCubit(this._repository) : super(const SessionsState());
  final SessionRepository _repository;

  Future<void> load() async {
    emit(const SessionsState());
    try {
      emit(SessionsState(loading: false, sessions: await _repository.openSessions()));
    } on Failure catch (e) {
      emit(SessionsState(loading: false, error: e.message));
    }
  }
}

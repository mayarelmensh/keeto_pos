import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/auth_session.dart';
import '../../data/repositories/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(LoginInitial());
  final AuthRepository _repository;

  Future<void> login(String identifier, String password) async {
    emit(LoginLoading());
    try {
      emit(LoginSuccess(await _repository.login(identifier, password)));
    } on Failure catch (e) {
      emit(LoginFailure(e.message));
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }
}

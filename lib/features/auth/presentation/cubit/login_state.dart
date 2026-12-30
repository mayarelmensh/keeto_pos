part of 'login_cubit.dart';

sealed class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  LoginSuccess(this.session);
  final AuthSession session;
}

class LoginFailure extends LoginState {
  LoginFailure(this.message);
  final String message;
}

abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginError extends LoginState {
  final String message;
  LoginError(this.message);
}

class PasswordChanging extends LoginState {}

class PasswordChanged extends LoginState {}

class PasswordChangeError extends LoginState {
  final String message;
  PasswordChangeError(this.message);
}

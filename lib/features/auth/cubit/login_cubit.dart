import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/auth_service.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthService _authService;
  final AuthCubit _authCubit;

  LoginCubit(this._authService, this._authCubit) : super(LoginInitial());

  Future<void> login(String email, String password) async {
    emit(LoginLoading());
    try {
      await _authCubit.signIn(email, password);
      emit(LoginSuccess());
    } on Exception catch (e) {
      emit(LoginError(e.toString()));
    }
  }

  Future<void> changePassword(String newPassword) async {
    emit(PasswordChanging());
    try {
      await _authService.changePassword(newPassword);
      emit(PasswordChanged());
    } on Exception catch (e) {
      emit(PasswordChangeError(e.toString()));
    }
  }
}

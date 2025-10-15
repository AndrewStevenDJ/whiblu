// In lib/src/features/auth/application/login_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginInitial());

  void toggleRememberMe(bool newValue) {
    final bool value = newValue;
    final current = state;
    if (current is LoginLoading) {
      emit(LoginLoading(isRememberMeChecked: value));
    } else if (current is LoginSuccess) {
      emit(LoginSuccess(isRememberMeChecked: value));
    } else if (current is LoginError) {
      emit(LoginError(current.message, isRememberMeChecked: value));
    } else {
      // LoginInitial y fallback
      emit(LoginInitial(isRememberMeChecked: value));
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      emit(LoginError('Email y contraseña son obligatorios',
          isRememberMeChecked: state.isRememberMeChecked));
      return;
    }

    emit(LoginLoading(isRememberMeChecked: state.isRememberMeChecked));

    await Future.delayed(const Duration(seconds: 2));

    // Validación estricta de credenciales
    if (email.trim() == 'test@javerage.com' && password == '5ecret4') {
      emit(LoginSuccess(isRememberMeChecked: state.isRememberMeChecked));
    } else {
      emit(LoginError('Credenciales inválidas. Inténtalo de nuevo.',
          isRememberMeChecked: state.isRememberMeChecked));
    }
  }
}
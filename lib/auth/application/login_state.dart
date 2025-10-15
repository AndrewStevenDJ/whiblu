// In lib/src/features/auth/application/login_state.dart
// Estados sellados para el flujo de Login
sealed class LoginState {
  final bool isRememberMeChecked;
  const LoginState(this.isRememberMeChecked);
}

class LoginInitial extends LoginState {
  const LoginInitial({bool isRememberMeChecked = false})
      : super(isRememberMeChecked);
}

class LoginLoading extends LoginState {
  const LoginLoading({required bool isRememberMeChecked})
      : super(isRememberMeChecked);
}

class LoginSuccess extends LoginState {
  const LoginSuccess({required bool isRememberMeChecked})
      : super(isRememberMeChecked);
}

class LoginError extends LoginState {
  final String message;
  const LoginError(this.message, {required bool isRememberMeChecked})
      : super(isRememberMeChecked);
}
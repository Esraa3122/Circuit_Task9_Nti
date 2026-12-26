class AuthState {
  const AuthState({this.register = false, this.error, this.canVerify = false});
  final bool register;
  final String? error;
  final bool canVerify;
}

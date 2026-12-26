import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/auth/cubit/auth_state.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

/// Form state lasts for one account screen. Credentials stay out of emitted states.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.shop) : super(const AuthState());
  final ShopCubit shop;
  ({String email, String phone})? _pending;

  void toggleMode() {
    _pending = null;
    emit(AuthState(register: !state.register));
  }

  void clearError() => emit(AuthState(register: state.register));

  void prepareVerification() => emit(const AuthState());

  Future<bool> submit({
    required String email,
    required String password,
    required String name,
    required String mobile,
    bool verifying = false,
  }) async {
    if (shop.working) return false;
    final address = email.trim().toLowerCase();
    final register = state.register;
    final number = register ? MyValidators.mobile(mobile) : null;
    final recovery = verifying && _pending?.email == address
        ? _pending?.phone
        : null;
    _pending = null;
    try {
      await shop.signIn(
        address,
        password,
        name: register ? name.trim() : null,
        phone: number,
        recoveredMobile: recovery,
      );
      return true;
    } catch (error) {
      if (isClosed) return false;
      if (number != null && error is CheckSignIn) {
        _pending = (email: address, phone: number);
      }
      emit(
        AuthState(
          register: register,
          error: explain(error),
          canVerify: _pending != null,
        ),
      );
      return false;
    }
  }
}

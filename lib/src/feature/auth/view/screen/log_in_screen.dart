import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/auth/cubit/auth_cubit.dart';
import 'package:e_commerce_elect/src/feature/auth/view/widget/account_fields.dart';
import 'package:e_commerce_elect/src/feature/profile/view/screen/profile_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

class LogInScreen extends StatelessWidget {
  const LogInScreen({super.key, this.purpose});
  final String? purpose;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(context.read<ShopCubit>()),
      child: _AccountBody(purpose: purpose),
    );
  }
}

class _AccountBody extends StatefulWidget {
  const _AccountBody({this.purpose});
  final String? purpose;

  @override
  State<_AccountBody> createState() => _AccountBodyState();
}

class _AccountBodyState extends State<_AccountBody> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController(),
      phone = TextEditingController(),
      name = TextEditingController();
  final errorKey = GlobalKey();
  final fieldKeys = <String, GlobalKey<FormFieldState<String>>>{};

  void reveal(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: .35,
          duration: const Duration(milliseconds: 180),
        );
      }
    });
  }

  @override
  void dispose() {
    for (final c in [email, password, confirm, phone, name]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit(ShopCubit shop, {bool verifying = false}) async {
    FocusScope.of(context).unfocus();
    if (shop.working) return;
    final auth = context.read<AuthCubit>();
    auth.clearError();
    if (!form.currentState!.validate()) {
      final first = fieldKeys.values
          .where((key) => key.currentState?.hasError ?? false)
          .firstOrNull;
      if (first != null) reveal(first);
      return;
    }
    final register = auth.state.register;
    final ok = await auth.submit(
      email: email.text,
      password: password.text,
      name: name.text,
      mobile: phone.text,
      verifying: verifying,
    );
    if (!mounted) return;
    if (!ok) {
      reveal(errorKey);
      return;
    }
    feedback(
      context,
      shop.state.mobileSaveFailed
          ? 'Signed in. Mobile could not be saved. Retry in Edit profile.'
          : register
          ? 'Account created. You’re signed in.'
          : 'Signed in successfully',
    );
    Navigator.pop(context);
  }

  void verifySignIn(ShopCubit shop) {
    if (shop.working) return;
    confirm.clear();
    context.read<AuthCubit>().prepareVerification();
    // Rebuild with only the login fields before validating.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) submit(shop, verifying: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    final user = shop.user;
    final auth = context.watch<AuthCubit>().state;
    final register = auth.register;
    final error = auth.error;
    final canVerify = auth.canVerify;
    return PopScope(
      canPop: !shop.working,
      child: Scaffold(
        appBar: AppBar(title: const Wordmark(size: 30)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 470),
                child: Reveal(
                  child: Glass(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (user != null && shop.working) ...[
                            const ProgressLabel(
                              'Signed in. Loading your account…',
                            ),
                          ] else if (user != null) ...[
                            const ProfileScreen(),
                          ] else ...[
                            Text(
                              register ? 'Create an account' : 'Welcome back',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              localDemo
                                  ? 'Local demo only. Create a separate test account on this computer. Do not use your Route password.'
                                  : widget.purpose == null
                                  ? 'Use test details only. Sign in to shop and save favorites.'
                                  : '${register ? "Create an account" : "Sign in"} to ${widget.purpose}. Use test details only.',
                              style: const TextStyle(color: mist),
                            ),
                            const SizedBox(height: 22),
                            AccountFields(
                              register: register,
                              enabled: !shop.working,
                              name: name,
                              phone: phone,
                              email: email,
                              password: password,
                              confirm: confirm,
                              fieldKeys: fieldKeys,
                            ),
                            if (error != null)
                              Padding(
                                key: errorKey,
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Text(
                                  error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            if (canVerify)
                              OutlinedButton.icon(
                                icon: const Icon(Icons.login),
                                label: const Text('Check with sign-in'),
                                onPressed: shop.working
                                    ? null
                                    : () => verifySignIn(shop),
                              ),
                            FilledButton(
                              onPressed: shop.working
                                  ? null
                                  : () => submit(shop),
                              child: shop.working
                                  ? const ProgressLabel('Please wait…')
                                  : Text(
                                      register ? 'Create account' : 'Sign in',
                                    ),
                            ),
                            TextButton(
                              onPressed: shop.working
                                  ? null
                                  : () {
                                      final address = email.text;
                                      form.currentState?.reset();
                                      email.text = address;

                                      password.clear();
                                      confirm.clear();
                                      context.read<AuthCubit>().toggleMode();
                                    },
                              child: Text(
                                register
                                    ? 'Already registered? Sign in'
                                    : 'New to Circuit? Create an account',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

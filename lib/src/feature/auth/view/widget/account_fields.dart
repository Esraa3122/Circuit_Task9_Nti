import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/auth/view/widget/text_form_field.dart';

class AccountFields extends StatelessWidget {
  const AccountFields({
    super.key,
    required this.register,
    required this.enabled,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.confirm,
    required this.fieldKeys,
  });
  final bool register, enabled;
  final TextEditingController name, phone, email, password, confirm;
  final Map<String, GlobalKey<FormFieldState<String>>> fieldKeys;

  @override
  Widget build(BuildContext context) {
    Widget field(
      String label,
      TextEditingController c,
      IconData icon,
      String? Function(String?) check, {
      bool secret = false,
      TextInputType? keyboard,
    }) => AuthInput(
      fieldKey: fieldKeys.putIfAbsent(
        label,
        () => GlobalKey<FormFieldState<String>>(),
      ),
      label: label,
      controller: c,
      icon: icon,
      validator: check,
      keyboard: keyboard,
      enabled: enabled,
      hint: c == phone
          ? '01000000000'
          : c == password && register
          ? 'At least 8 characters'
          : null,
      secret: secret,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (register) ...[
          field(
            'Full name',
            name,
            Icons.person_outline,
            MyValidators.displayNameValidator,
          ),
          field(
            'Egyptian mobile',
            phone,
            Icons.phone_outlined,
            MyValidators.phoneValidator,
            keyboard: TextInputType.phone,
          ),
        ],
        field(
          'Email address',
          email,
          Icons.alternate_email,
          MyValidators.emailValidator,
          keyboard: TextInputType.emailAddress,
        ),
        field(
          'Password',
          password,
          Icons.lock_outline,
          register
              ? MyValidators.passwordValidator
              : (v) => v == null || v.isEmpty ? 'Enter your password' : null,
          secret: true,
        ),
        if (register)
          field(
            'Confirm password',
            confirm,
            Icons.lock_outline,
            (v) => v != password.text ? 'Passwords do not match' : null,
            secret: true,
          ),
      ],
    );
  }
}

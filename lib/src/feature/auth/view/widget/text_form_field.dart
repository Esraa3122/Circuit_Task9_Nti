import 'package:flutter/material.dart';

class AuthInput extends StatefulWidget {
  const AuthInput({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    required this.enabled,
    this.hint,
    this.keyboard,
    this.secret = false,
    super.key,
  });
  final GlobalKey<FormFieldState<String>> fieldKey;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType? keyboard;
  final bool enabled, secret;

  @override
  State<AuthInput> createState() => _AuthInputState();
}

class _AuthInputState extends State<AuthInput> {
  bool visible = false;

  @override
  void didUpdateWidget(AuthInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || oldWidget.controller != widget.controller) {
      visible = false;
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      key: widget.fieldKey,
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: widget.secret && !visible,
      enableSuggestions: !widget.secret,
      keyboardType: widget.keyboard,
      validator: widget.validator,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorMaxLines: 3,
        prefixIcon: Icon(widget.icon),
        suffixIcon: widget.secret
            ? IconButton(
                tooltip: visible ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => visible = !visible),
                icon: Icon(
                  visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              )
            : null,
      ),
    ),
  );
}

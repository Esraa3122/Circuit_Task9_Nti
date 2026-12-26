import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/card_face.dart';

class PaymentFields extends StatefulWidget {
  const PaymentFields(
    this.method, {
    required this.enabled,
    required this.changed,
    super.key,
  });
  final PaymentMethod method;
  final bool enabled;
  final VoidCallback changed;

  @override
  State<PaymentFields> createState() => PaymentFieldsState();
}

class PaymentFieldsState extends State<PaymentFields> {
  final number = TextEditingController(),
      holder = TextEditingController(),
      expiry = TextEditingController(),
      code = TextEditingController(),
      mobile = TextEditingController();
  final keys = List.generate(5, (_) => GlobalKey<FormFieldState<String>>());
  final security = FocusNode();
  bool get card => widget.method == PaymentMethod.card;
  GlobalKey? get invalid =>
      keys.where((k) => k.currentState?.hasError ?? false).firstOrNull;
  DemoPayment get payment => card
      ? DemoPayment.card(
          number: number.text,
          holder: holder.text,
          expiry: expiry.text,
          code: code.text,
        )
      : DemoPayment.wallet(mobile.text);

  void clearCode() => code.clear();

  @override
  void dispose() {
    for (final field in [number, holder, expiry, code, mobile]) {
      field.dispose();
    }
    security.dispose();
    super.dispose();
  }

  void fill() {
    FocusScope.of(context).unfocus();
    widget.changed();
    if (card) {
      number.text = '4242 4242 4242 4242';
      holder.text = 'Demo Shopper';
      expiry.text =
          '12/${((DateTime.now().year + 4) % 100).toString().padLeft(2, '0')}';
      code.text = '123';
    } else {
      mobile.text = DemoPayment.walletNumber;
    }
    for (final key in keys) {
      key.currentState?.validate();
    }
  }

  Widget field(
    int id,
    TextEditingController ctl,
    String label,
    String? Function(String?) validator, {
    IconData? icon,
    String? hint,
    TextInputFormatter? format,
  }) => TextFormField(
    key: keys[id],
    controller: ctl,
    validator: validator,
    enabled: widget.enabled,
    keyboardType: id == 1
        ? TextInputType.name
        : id == 4
        ? TextInputType.phone
        : TextInputType.number,
    focusNode: id == 3 ? security : null,
    textInputAction: id == 3 || id == 4
        ? TextInputAction.done
        : TextInputAction.next,
    obscureText: id == 3,
    enableSuggestions: false,
    autocorrect: false,
    autofillHints: null,
    inputFormatters: [
      ?format,
      LengthLimitingTextInputFormatter([19, 40, 5, 3, 20][id]),
    ],
    onChanged: (_) => widget.changed(),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      errorMaxLines: 2,
      prefixIcon: icon == null ? null : Icon(icon),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 13);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card) ...[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 385),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  number,
                  holder,
                  expiry,
                  security,
                ]),
                builder: (_, _) => CardFace(
                  name: holder.text.trim().isEmpty
                      ? 'DEMO SHOPPER'
                      : holder.text.toUpperCase(),
                  number: number.text,
                  expiry: expiry.text.isEmpty ? 'MM/YY' : expiry.text,
                  back: security.hasFocus,
                ),
              ),
            ),
          ),
          gap,
        ],
        Text(
          card
              ? 'Use test details only. For a decline, replace the sample number with 4000 0000 0000 0002.'
              : 'Use 01000000000 for a test payment or 01000000001 for a decline. No SMS will be sent.',
          style: const TextStyle(color: mist, fontSize: 13, height: 1.4),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.enabled ? fill : null,
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: Text(card ? 'Fill demo card' : 'Fill demo wallet'),
          ),
        ),
        if (card) ...[
          field(
            0,
            number,
            'Demo card number',
            DemoPayment.checkCard,
            hint: '4242 4242 4242 4242',
            icon: Icons.credit_card,
            format: const _Groups(16, 4, ' '),
          ),
          gap,
          field(
            1,
            holder,
            'Cardholder name',
            DemoPayment.checkHolder,
            icon: Icons.person_outline,
            hint: 'Demo Shopper',
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: field(
                  2,
                  expiry,
                  'Expiry',
                  DemoPayment.checkExpiry,
                  hint: 'MM/YY',
                  format: const _Groups(4, 2, '/'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: field(
                  3,
                  code,
                  'CVV',
                  DemoPayment.checkCode,
                  hint: '123',
                  format: const _Groups(3, 3, ''),
                ),
              ),
            ],
          ),
        ] else
          field(
            4,
            mobile,
            'Demo wallet number',
            DemoPayment.checkWallet,
            hint: DemoPayment.walletNumber,
            icon: Icons.phone_android,
          ),
      ],
    );
  }
}

class _Groups extends TextInputFormatter {
  const _Groups(this.limit, this.group, this.separator);
  final int limit, group;
  final String separator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String clean(String s) =>
        DemoPayment.digits(s).replaceAll(RegExp('[^0-9]'), '');
    final all = clean(newValue.text);
    final text = all.substring(0, all.length.clamp(0, limit));
    final out = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % group == 0) out.write(separator);
      out.write(text[i]);
    }
    final n = clean(
      newValue.text.substring(
        0,
        newValue.selection.extentOffset.clamp(0, newValue.text.length),
      ),
    ).length;
    final pos = n + (n == 0 ? 0 : (n - 1) ~/ group) * separator.length;
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(offset: pos.clamp(0, out.length)),
    );
  }
}

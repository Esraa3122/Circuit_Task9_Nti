import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';

class PaymentOption extends StatelessWidget {
  const PaymentOption(
    this.item, {
    required this.method,
    required this.enabled,
    required this.onSelect,
    super.key,
  });
  final PaymentMethod item, method;
  final bool enabled;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    final active = method == item;
    final (icon, note) = switch (item) {
      PaymentMethod.cash => (
        Icons.payments_outlined,
        'Pay when your order arrives',
      ),
      PaymentMethod.card => (Icons.credit_card_rounded, 'Use a demo card'),
      PaymentMethod.wallet => (
        Icons.account_balance_wallet_outlined,
        'Confirm with a test mobile number',
      ),
    };
    return Semantics(
      selected: active,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Material(
          color: active ? const Color(0x47231f35) : const Color(0x24231f35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: BorderSide(color: active ? lilac : Colors.white24),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: !enabled || active
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    onSelect(item);
                  },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(icon, color: active ? peach : mist),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          note,
                          style: const TextStyle(color: mist, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    active ? Icons.check_circle : Icons.circle_outlined,
                    color: active ? lilac : mist,
                    size: 21,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

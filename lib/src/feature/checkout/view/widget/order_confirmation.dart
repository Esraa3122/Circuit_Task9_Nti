import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/outcome_icon.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/orders/view/screen/orders_screen.dart';
import 'package:e_commerce_elect/src/feature/orders/view/widget/order_summary.dart';

class OrderConfirmation extends StatelessWidget {
  const OrderConfirmation(this.order, {super.key});
  final Receipt order;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OutcomeIcon(success: true),
        gap,
        Text(
          'Order confirmed',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          order.id,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mist),
        ),
        gap,
        Text(
          order.paymentLabel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: peach,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Demo order only. No charge or delivery.',
          textAlign: TextAlign.center,
          style: TextStyle(color: mist),
        ),
        gap,
        Glass(child: OrderSummary(order.lines)),
        gap,
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Continue shopping'),
        ),
        TextButton(
          onPressed: () => showOrders(context),
          child: const Text('My orders'),
        ),
      ],
    );
  }
}

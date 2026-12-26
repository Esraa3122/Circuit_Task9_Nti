import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary(this.lines, {super.key});
  final List<BagLine> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        for (final item in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.quantity} × ${item.name}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 14),
                Text(money(item.totalPrice)),
              ],
            ),
          ),
        const Row(
          children: [
            Expanded(child: Text('Delivery')),
            Text('Free'),
          ],
        ),
        const Divider(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              money(lines.fold<num>(0, (sum, p) => sum + p.totalPrice)),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: peach,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/orders/view/widget/order_summary.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

void showOrders(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const OrdersScreen()),
);

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopCubit>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'Demo receipts on this device',
                  style: TextStyle(color: mist),
                ),
                if (orders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Column(
                      children: [EmptyArt('orders'), Text('No orders yet')],
                    ),
                  ),
                for (final order in orders)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Glass(
                      child: ExpansionTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(order.id),
                        subtitle: Text(
                          '${order.date.toLocal().toString().substring(0, 16)}  ·  ${money(order.total)}',
                        ),
                        children: [
                          Text(
                            order.paymentLabel,
                            style: const TextStyle(color: lilac),
                          ),
                          OrderSummary(order.lines),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

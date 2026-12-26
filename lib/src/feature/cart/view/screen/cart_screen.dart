import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/widget/shopping_list_body.dart';
import 'package:e_commerce_elect/src/feature/cart/view/widget/clear_bag_button.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/screen/checkout_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    return ShoppingListBody(
      bag: true,
      onBrowse: onBrowse,
      items: shop.bag,
      problem: shop.cartError,
      reload: shop.refresh,
      headerAction: shop.bag.isEmpty ? null : const ClearBagButton(),
      footer: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: FilledButton.icon(
          onPressed: shop.working
              ? null
              : () async {
                  final done = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                  );
                  if (done == true && context.mounted) onBrowse();
                },
          icon: const Icon(Icons.lock_outline),
          label: Text('Checkout  ·  ${money(shop.total)}'),
        ),
      ),
    );
  }
}

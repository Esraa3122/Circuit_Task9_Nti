import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/core/widget/shopper_access.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

Future<void> shopProduct(
  BuildContext context,
  StoreProduct product, {
  required bool save,
}) async {
  final shop = context.read<ShopCubit>();
  final wasGuest = shop.user == null;
  if (!await requireAccount(
        context,
        save ? 'save this favorite' : 'add this item to your bag',
      ) ||
      !context.mounted) {
    return;
  }
  if (wasGuest && save && shop.saved(product.id)) {
    feedback(context, 'Already in your favorites');
    return;
  }
  await shop.change(context, product, save ? ShopAction.save : ShopAction.add);
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.product, {super.key});
  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final saved = context.select((ShopCubit shop) => shop.saved(product.id));
    final task = context.select((ShopCubit shop) => shop.task);
    return IconButton.filled(
      tooltip: (saved ? 'Unsave ' : 'Save ') + product.name,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xca211a2d),
        foregroundColor: saved ? peach : Colors.white,
      ),
      onPressed: task != null
          ? null
          : () => shopProduct(context, product, save: true),
      icon: task == ShopAction.save.taskFor(product.id)
          ? const Busy(small: true)
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 170),
              child: Icon(
                saved ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(saved),
                size: 19,
              ),
            ),
    );
  }
}

class AddToBagButton extends StatelessWidget {
  const AddToBagButton(this.product, {super.key});
  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final task = context.select((ShopCubit shop) => shop.task);
    return IconButton(
      tooltip: 'Add ${p.name} to bag',
      visualDensity: VisualDensity.compact,
      onPressed: !p.available || task != null
          ? null
          : () => shopProduct(context, p, save: false),
      icon: task == ShopAction.add.taskFor(p.id)
          ? const Busy(small: true)
          : const Icon(Icons.add_shopping_cart_outlined, size: 19),
    );
  }
}

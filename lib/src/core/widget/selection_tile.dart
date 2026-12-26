import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

class SelectionAction extends StatelessWidget {
  const SelectionAction(
    this.item,
    this.label,
    this.icon,
    this.action, {
    super.key,
  });
  final ShopProduct item;
  final String label;
  final ShopAction action;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    return IconButton(
      tooltip: '$label ${item.name}',
      onPressed: shop.working ? null : () => shop.change(context, item, action),
      icon: shop.task == action.taskFor(item.id)
          ? const Busy(small: true)
          : Icon(icon, color: action == ShopAction.save ? peach : null),
    );
  }
}

class SelectionTile extends StatelessWidget {
  const SelectionTile(this.p, {this.line, super.key});
  final ShopProduct p;
  final BagLine? line;

  @override
  Widget build(BuildContext context) {
    final bag = line != null;
    return Glass(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(dimension: 68, child: ProductImage(p.image)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  money(bag ? line!.totalPrice : p.price),
                  style: const TextStyle(color: peach),
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (bag) ...[
                      SelectionAction(
                        p,
                        'Remove one',
                        Icons.remove_circle_outline,
                        ShopAction.remove,
                      ),
                      Text('${line!.quantity}'),
                      SelectionAction(
                        p,
                        'Add one',
                        Icons.add_circle_outline,
                        ShopAction.add,
                      ),
                      SelectionAction(
                        p,
                        'Delete',
                        Icons.delete_outline,
                        ShopAction.delete,
                      ),
                    ] else ...[
                      SelectionAction(
                        p,
                        'Unsave',
                        Icons.favorite,
                        ShopAction.save,
                      ),
                      SelectionAction(
                        p,
                        'Add',
                        Icons.add_shopping_cart_outlined,
                        ShopAction.add,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

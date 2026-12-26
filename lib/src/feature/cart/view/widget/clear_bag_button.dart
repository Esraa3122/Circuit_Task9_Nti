import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

class ClearBagButton extends StatelessWidget {
  const ClearBagButton({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    return IconButton(
      tooltip: 'Clear bag',
      onPressed: shop.working || shop.cartError != null
          ? null
          : () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear your bag?'),
                  content: const Text('All items will be removed.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted && shop.bag.isNotEmpty) {
                await shop.change(context, shop.bag.first, ShopAction.clear);
              }
            },
      icon: const Icon(Icons.delete_sweep_outlined),
    );
  }
}

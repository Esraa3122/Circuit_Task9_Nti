import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/product_actions.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.product, {super.key});
  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final shop = context.watch<ShopCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(p.category),
        actions: [SaveButton(p), const SizedBox(width: 8)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: AspectRatio(
                  aspectRatio: p.image.startsWith('assets/') ? 1 : 1.55,
                  child: Hero(
                    tag: p.id,
                    child: ProductImage(p.image, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Reveal(
                child: Glass(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.brand, style: const TextStyle(color: peach)),
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.3,
                        ),
                      ),
                      if (p.rating != null)
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: lilac,
                              size: 17,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${p.rating}',
                              style: const TextStyle(color: lilac),
                            ),
                          ],
                        ),
                      const SizedBox(height: 15),
                      Text(
                        p.description,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                      const Divider(height: 32),
                      Text(
                        p.formatPrice(p.price),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: !p.available || shop.working
                            ? null
                            : () => shopProduct(context, p, save: false),
                        icon: shop.working
                            ? const Busy(small: true)
                            : const Icon(Icons.shopping_bag_outlined),
                        label: Text(
                          shop.task == ShopAction.add.taskFor(p.id)
                              ? 'Adding…'
                              : p.available
                              ? 'Add to bag'
                              : 'Out of stock',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

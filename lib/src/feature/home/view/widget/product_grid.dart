import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.items,
    required this.open,
    required this.useArtwork,
  });
  final List<StoreProduct> items;
  final ValueChanged<StoreProduct> open;
  final bool useArtwork;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    sliver: SliverLayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final cols = (c.crossAxisExtent / (151 * scale.clamp(1, 2)))
            .floor()
            .clamp(1, 4)
            .toInt();
        final width = (c.crossAxisExtent - (cols - 1) * 12) / cols;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: width * .86 + 110 * scale,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => ProductCard(
            product: items[i],
            useArtwork: useArtwork,
            onOpen: () => open(items[i]),
          ),
        );
      },
    ),
  );
}

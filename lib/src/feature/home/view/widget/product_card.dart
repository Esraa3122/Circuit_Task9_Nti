import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/product_actions.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onOpen,
    required this.useArtwork,
  });
  final bool useArtwork;
  final StoreProduct product;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final tile = useArtwork ? featuredTiles[p.id] : null;
    final image = tile == null
        ? p.image
        : 'assets/storefront/${tile.asset}.webp';

    return Glass(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: onOpen,
                  child: Semantics(
                    button: true,
                    label: 'View ${p.name}',
                    child: Hero(tag: p.id, child: ProductImage(image)),
                  ),
                ),
                Positioned(top: 4, right: 4, child: SaveButton(p)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: mist),
                ),
                InkWell(
                  onTap: onOpen,
                  child: Text(
                    tile?.label ?? p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          p.formatPrice(p.price),
                          maxLines: 1,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: peach,
                          ),
                        ),
                      ),
                    ),
                    AddToBagButton(p),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/widget/shopping_list_body.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class FavScreen extends StatelessWidget {
  const FavScreen({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    return ShoppingListBody(
      bag: false,
      onBrowse: onBrowse,
      items: shop.favorites,
      problem: shop.favoritesError,
      reload: shop.refreshFavorites,
    );
  }
}

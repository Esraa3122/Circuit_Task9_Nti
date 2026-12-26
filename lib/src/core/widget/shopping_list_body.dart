import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/core/widget/empty_selection.dart';
import 'package:e_commerce_elect/src/core/widget/selection_tile.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class ShoppingListBody extends StatelessWidget {
  const ShoppingListBody({
    super.key,
    required this.bag,
    required this.onBrowse,
    required this.items,
    required this.problem,
    required this.reload,
    this.headerAction,
    this.footer,
  });
  final List<ShopProduct> items;
  final String? problem;
  final VoidCallback reload;
  final Widget? headerAction, footer;
  final bool bag;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    final account = shop.user;
    if (account == null) {
      return const Center(child: Text('Sign in to continue.'));
    }
    final lines = shop.bag;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  bag ? 'Shopping bag' : 'Favorites',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: bag ? 'Refresh bag' : 'Refresh favorites',
                onPressed: shop.working ? null : reload,
                icon: const Icon(Icons.refresh),
              ),
              ?headerAction,
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              bag
                  ? 'Account bag • ${account.name}'
                  : 'Account favorites • ${account.name}',
              style: const TextStyle(color: mist),
            ),
          ),
          if (shop.task == (bag ? 'refresh' : 'favorites'))
            Expanded(
              child: Center(
                child: ProgressLabel(
                  bag ? 'Updating bag…' : 'Updating favorites…',
                ),
              ),
            )
          else if (problem != null)
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Glass(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined),
                        Text(problem!),
                        TextButton(
                          onPressed: shop.working ? null : reload,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else if (items.isEmpty)
            EmptySelection(bag: bag, onBrowse: onBrowse)
          else ...[
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, i) => const SizedBox(height: 10),
                itemBuilder: (_, i) =>
                    SelectionTile(items[i], line: bag ? lines[i] : null),
              ),
            ),
            ?footer,
          ],
        ],
      ),
    );
  }
}

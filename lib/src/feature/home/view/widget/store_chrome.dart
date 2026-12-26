import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/orders/view/screen/orders_screen.dart';
import 'package:e_commerce_elect/src/feature/profile/view/widget/portrait.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class StoreHeader extends StatelessWidget {
  const StoreHeader({required this.onAccount, super.key});
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 14, 8),
      child: Row(
        children: [
          const Expanded(child: Wordmark(size: 36)),
          if (localDemo)
            const Text(
              'Local demo',
              style: TextStyle(
                color: peach,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (shop.user != null)
            IconButton(
              tooltip: 'My orders',
              onPressed: () => showOrders(context),
              icon: const Icon(Icons.receipt_long_outlined),
            ),
          IconButton(
            tooltip: 'Account',
            onPressed: shop.working ? null : () => onAccount(),
            icon: shop.user == null
                ? const Icon(Icons.account_circle_outlined)
                : Portrait(
                    shop.profile.avatar,
                    shop.profile.alias.isEmpty
                        ? shop.user!.name
                        : shop.profile.alias,
                    size: 31,
                  ),
          ),
        ],
      ),
    );
  }
}

class StoreNavigation extends StatelessWidget {
  const StoreNavigation({
    required this.tab,
    required this.onSelected,
    super.key,
  });
  final int tab;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = context.select((ShopCubit s) => s.count);
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 610),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: Glass(
              radius: 24,
              child: NavigationBar(
                backgroundColor: Colors.transparent,
                indicatorColor: const Color(0x55c2a1f0),
                height: 62,
                selectedIndex: tab,
                onDestinationSelected: onSelected,
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded),
                    label: 'Shop',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.favorite_border_rounded),
                    selectedIcon: Icon(Icons.favorite),
                    label: 'Favorites',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: const Icon(Icons.shopping_bag_outlined),
                    ),
                    label: 'Bag',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

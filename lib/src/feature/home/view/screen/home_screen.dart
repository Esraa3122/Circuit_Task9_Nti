import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/widget/shopper_access.dart';
import 'package:e_commerce_elect/src/feature/auth/view/screen/log_in_screen.dart';
import 'package:e_commerce_elect/src/feature/cart/view/screen/cart_screen.dart';
import 'package:e_commerce_elect/src/feature/fav/view/screen/fav_screen.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/view/refactors/home_body.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/store_chrome.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.catalog});
  final DataHome catalog;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HomeCubit(catalog)..load(),
    child: const _StoreShell(),
  );
}

class _StoreShell extends StatefulWidget {
  const _StoreShell();

  @override
  State<_StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<_StoreShell> {
  int tab = 0;

  void choose(int i) async {
    if (i != 3) {
      if (i != 0 &&
          !await requireAccount(
            context,
            i == 1 ? 'view favorites' : 'open your bag',
          )) {
        return;
      }
      if (!mounted) return;
      setState(() => tab = i);
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogInScreen()),
    );
    if (mounted && context.read<ShopCubit>().user == null) {
      setState(() => tab = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((ShopCubit shop) => shop.working);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              children: [
                StoreHeader(onAccount: () => choose(3)),
                if (busy)
                  const LinearProgressIndicator(
                    semanticsLabel: 'Updating your shop',
                  ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: switch (tab) {
                      1 => FavScreen(onBrowse: () => choose(0)),
                      2 => CartScreen(onBrowse: () => choose(0)),
                      _ => const HomeBody(),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: StoreNavigation(tab: tab, onSelected: choose),
    );
  }
}

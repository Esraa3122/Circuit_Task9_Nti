import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/details/view/screen/details_screen.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/catalog_controls.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/product_grid.dart';
import 'package:e_commerce_elect/src/feature/home/view/widget/spotlight.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (context, data) => switch (data.phase) {
      CatalogPhase.loading => const CatalogLoading(),
      CatalogPhase.failed => Center(
        child: Glass(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('The collection could not be loaded.'),
              TextButton(
                onPressed: context.read<HomeCubit>().load,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
      CatalogPhase.ready => _Collection(data),
    },
  );
}

class _Collection extends StatelessWidget {
  const _Collection(this.data);
  final HomeState data;

  @override
  Widget build(BuildContext context) {
    void open(StoreProduct p) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(p)),
    );
    final all = data.products;
    final hero = all
        .where((p) => p.name.toLowerCase().contains('headphones'))
        .firstOrNull;
    return CustomScrollView(
      key: const PageStorageKey('catalog-scroll'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hero != null &&
                    !data.searching &&
                    data.category == 'All') ...[
                  Spotlight([
                    hero,
                    ...all.where((item) => item.id != hero.id).take(2),
                  ], open),
                  const SizedBox(height: 18),
                ],
                CatalogControls(data, key: const ValueKey('search-controls')),
              ],
            ),
          ),
        ),
        if (data.results.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [EmptyArt('search'), Text('No matching products')],
              ),
            ),
          ),
        ProductGrid(
          items: data.results,
          open: open,
          useArtwork: !data.searching,
        ),
      ],
    );
  }
}

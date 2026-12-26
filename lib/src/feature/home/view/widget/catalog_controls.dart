import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';

class CatalogControls extends StatefulWidget {
  const CatalogControls(this.data, {super.key});
  final HomeState data;

  @override
  State<CatalogControls> createState() => _CatalogControlsState();
}

class _CatalogControlsState extends State<CatalogControls> {
  late final search = TextEditingController(text: widget.data.query);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final cubit = context.read<HomeCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: search,
          onChanged: cubit.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search products or brands',
            suffixIcon: !data.searching
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      search.clear();
                      cubit.search('');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        if (data.offline)
          Row(
            children: [
              const Expanded(
                child: Text(
                  localDemo
                      ? 'Local API unavailable. Restart the launcher.'
                      : 'Route unavailable. Sample products only. Use Run-Local-Chrome.bat to try checkout.',
                  style: TextStyle(color: mist),
                ),
              ),
              TextButton(onPressed: cubit.load, child: const Text('Retry')),
            ],
          ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final name in data.categories)
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(name),
                    selected: data.category == name,
                    showCheckmark: false,
                    selectedColor: lilac,
                    labelStyle: TextStyle(
                      color: data.category == name ? ink : Colors.white,
                    ),
                    backgroundColor: const Color(0x553e3349),
                    onSelected: (_) => cubit.category(name),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text(
                'The collection',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.8,
                ),
              ),
            ),
            PopupMenuButton<CatalogSort>(
              tooltip: 'Sort products',
              icon: const Icon(Icons.tune),
              initialValue: data.sort,
              onSelected: cubit.sort,
              itemBuilder: (_) => [
                for (final v in CatalogSort.values)
                  PopupMenuItem(value: v, child: Text(v.label)),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

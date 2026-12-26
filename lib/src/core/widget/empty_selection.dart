import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';

class EmptySelection extends StatelessWidget {
  const EmptySelection({required this.bag, required this.onBrowse, super.key});
  final bool bag;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Center(
      child: SingleChildScrollView(
        child: Glass(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmptyArt(bag ? 'bag' : 'favorites'),
              const SizedBox(height: 12),
              Text(
                bag ? 'Your bag is empty' : 'No favorites yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onBrowse,
                child: const Text('Browse products'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

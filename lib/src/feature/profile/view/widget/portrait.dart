import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';

class Portrait extends StatelessWidget {
  const Portrait(this.index, this.name, {super.key, required this.size});
  final int index;
  final String name;
  final double size;
  static const labels = [
    'Peach curls',
    'Lilac scarf',
    'Indigo hoodie',
    'Mint headphones',
  ];

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().characters.firstOrNull?.toUpperCase() ?? 'C';
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: index < 0 || index >= 4
            ? ColoredBox(
                color: lilac,
                child: Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: size * .43,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                ),
              )
            : OverflowBox(
                minHeight: size * 2,
                maxHeight: size * 2,
                minWidth: size * 2,
                maxWidth: size * 2,
                alignment: [
                  Alignment.topLeft,
                  Alignment.topRight,
                  Alignment.bottomLeft,
                  Alignment.bottomRight,
                ][index],
                child: Image.asset(
                  'assets/storefront/portraits.webp',
                  excludeFromSemantics: true,
                  cacheWidth: 720,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }
}

class AvatarChoice extends StatelessWidget {
  const AvatarChoice(
    this.i, {
    required this.name,
    required this.selected,
    required this.onTap,
    super.key,
  });
  final int i;
  final String name;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = i < 0 ? 'Initial' : Portrait.labels[i];
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? peach : Colors.transparent,
                width: 2.5,
              ),
            ),
            padding: const EdgeInsets.all(3),
            child: Portrait(i, name, size: 51),
          ),
        ),
      ),
    );
  }
}

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';

class Spotlight extends StatefulWidget {
  const Spotlight(this.products, this.open, {super.key});
  final List<StoreProduct> products;
  final ValueChanged<StoreProduct> open;

  @override
  State<Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<Spotlight> {
  final controller = CarouselSliderController();
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final slides = widget.products;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final largeText = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, c) {
        final scale = (c.maxWidth / 380).clamp(.76, 1.0);
        final height = 220 * scale + 150 * (largeText - 1).clamp(0, 3);
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CarouselSlider.builder(
                carouselController: controller,
                options: CarouselOptions(
                  height: height,
                  viewportFraction: 1,
                  enableInfiniteScroll: false,
                  onPageChanged: (index, reason) =>
                      setState(() => selected = index),
                ),
                itemCount: slides.length,
                itemBuilder: (_, i, _) {
                  final p = slides[i];
                  final tile = featuredTiles[p.id];
                  final first = i == 0;
                  final title = first
                      ? 'Wireless\nheadphones'
                      : tile?.label ?? p.name;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (first)
                        Image.asset(
                          heroImage,
                          fit: BoxFit.cover,
                          alignment: const Alignment(.25, 0),
                        )
                      else ...[
                        const ColoredBox(color: Color(0xff392747)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FractionallySizedBox(
                            widthFactor: .56,
                            heightFactor: 1,
                            child: ProductImage(
                              tile == null
                                  ? p.image
                                  : 'assets/storefront/${tile.asset}.webp',
                            ),
                          ),
                        ),
                      ],
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            stops: const [0, .44, .72],
                            colors: first
                                ? const [
                                    Color(0xd121152c),
                                    Color(0x7621152c),
                                    Color(0x00181022),
                                  ]
                                : const [
                                    Color(0xff291c3d),
                                    Color(0xff392747),
                                    Color(0x00392747),
                                  ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20 * scale,
                            vertical: 10,
                          ),
                          child: SizedBox(
                            width: c.maxWidth * .56,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.brand.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    letterSpacing: 2,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: peach,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 32 * scale,
                                      height: 1.04,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                FilledButton.tonal(
                                  style: FilledButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14 * scale,
                                      vertical: 11,
                                    ),
                                    textStyle: TextStyle(
                                      fontSize: 14 * scale.clamp(.86, 1),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  onPressed: () => widget.open(p),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      first
                                          ? 'Explore headphones'
                                          : 'View product',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (slides.length > 1)
                        Positioned(
                          bottom: 7,
                          right: 10,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: ink.withValues(alpha: .72),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (int j = 0; j < slides.length; j++)
                                  Semantics(
                                    button: true,
                                    selected: selected == j,
                                    label: 'Featured product ${j + 1}',
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => motion
                                          ? controller.animateToPage(j)
                                          : controller.jumpToPage(j),
                                      child: SizedBox(
                                        width: 26,
                                        height: 30,
                                        child: Center(
                                          child: AnimatedContainer(
                                            duration: motion
                                                ? const Duration(
                                                    milliseconds: 200,
                                                  )
                                                : Duration.zero,
                                            width: selected == j ? 19 : 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: selected == j
                                                  ? lilac
                                                  : Colors.white54,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

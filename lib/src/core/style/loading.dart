import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';

class Busy extends StatelessWidget {
  const Busy({super.key, this.small = false});
  final bool small;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Icon(Icons.hourglass_top_rounded, size: small ? 16 : 20);
    }
    final color = IconTheme.of(context).color ?? const Color(0xffdfc7ff);
    return small
        ? SpinKitRing(color: color, size: 16, lineWidth: 2)
        : SpinKitThreeBounce(color: color, size: 15);
  }
}

class EmptyArt extends StatelessWidget {
  const EmptyArt(this.kind, {super.key});
  final String kind;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Lottie.asset(
      'assets/storefront/$kind.json',
      width: 164,
      height: 141,
      animate: !MediaQuery.disableAnimationsOf(context),
      repeat: false,
      errorBuilder: (_, _, _) => const SizedBox(
        height: 90,
        child: Icon(Icons.shopping_bag_outlined, size: 50),
      ),
    ),
  );
}

class Glow extends StatelessWidget {
  const Glow({super.key, this.child = const ColoredBox(color: Colors.white)});
  final Widget child;

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    enabled: !MediaQuery.disableAnimationsOf(context),
    baseColor: const Color(0xff443552),
    highlightColor: const Color(0xff836a93),
    period: const Duration(milliseconds: 1350),
    child: child,
  );
}

class CatalogLoading extends StatelessWidget {
  const CatalogLoading({super.key});

  Widget box(double h, {double? width, double r = 16}) => Container(
    width: width,
    height: h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(r),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading products…',
    liveRegion: true,
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: LayoutBuilder(
        builder: (context, c) {
          final n = (c.maxWidth / 151).floor().clamp(1, 4);
          final width = (c.maxWidth - (n - 1) * 12) / n;
          return Glow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                box(218, r: 24),
                const SizedBox(height: 18),
                box(56),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (int i = 0; i < 3; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: box(38, r: 10),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: box(22, width: 156),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 20,
                  children: [
                    for (int i = 0; i < n * 2; i++)
                      SizedBox(
                        width: width,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            box(width * .86),
                            const SizedBox(height: 12),
                            box(14, width: width * .76),
                            const SizedBox(height: 8),
                            box(12, width: width * .44),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

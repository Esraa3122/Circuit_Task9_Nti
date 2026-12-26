import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/core/style/loading.dart';

const ink = Color(0xff181322);
const mist = Color(0xffcdc3d7);
const lilac = Color(0xffdfc7ff);
const peach = Color(0xffffc8b5);
const heroImage = 'assets/storefront/aurora.webp';

ThemeData storeTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: lilac,
        brightness: Brightness.dark,
      ).copyWith(
        surface: ink,
        primary: lilac,
        onPrimary: ink,
        onSurface: const Color(0xfffbf6ff),
      );
  return ThemeData(
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: 'Roboto',
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        backgroundColor: lilac,
        foregroundColor: ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0x66271f35),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      hintStyle: const TextStyle(color: mist),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class Scene extends StatelessWidget {
  const Scene({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ink,
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Image(
          image: AssetImage('assets/storefront/lake.webp'),
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x9b15101e), Color(0xba251d32), Color(0xf315111e)],
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = EdgeInsets.zero,
  });
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x3d85778e), Color(0x7740364c)],
          ),
          border: Border.all(color: const Color(0x44f5eaff)),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    ),
  );
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(size * .27),
          // Fade the dark launcher tile into the scene while retaining the C.
          child: ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              1,
              0,
              0,
              0,
              0,
              0,
              1,
              0,
              0,
              0,
              0,
              0,
              1,
              0,
              0,
              1,
              1,
              1,
              0,
              -60,
            ]),
            child: Image.asset(
              'assets/storefront/mark.png',
              width: size,
              height: size,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Circuit',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: size * .77,
            letterSpacing: -1.4,
          ),
        ),
      ],
    ),
  );
}

class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (_, v, w) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: w),
    ),
  );
}

class ProductImage extends StatelessWidget {
  const ProductImage(this.source, {super.key, this.fit = BoxFit.cover});
  final String source;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: Color(0xff392e48),
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          semanticLabel: 'Photo unavailable',
          color: mist,
          size: 32,
        ),
      ),
    );
    if (source.isEmpty) return placeholder;
    if (source.startsWith('assets/storefront/')) {
      return Image.asset(
        source,
        fit: fit,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, sync) => sync || frame != null
            ? child
            : const ColoredBox(color: Color(0xff443552)),
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    final raw = coverUrl(source);
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        !(uri.isScheme('https') ||
            (kIsWeb && raw.startsWith('/Route-Academy-products/')))) {
      return placeholder;
    }
    final url = uri.hasScheme ? raw : Uri.base.resolveUri(uri).toString();
    return LayoutBuilder(
      builder: (context, c) {
        final pixels = c.maxWidth * MediaQuery.devicePixelRatioOf(context);
        final decodeWidth = pixels <= 240
            ? 240
            : pixels <= 540
            ? 540
            : 1080;
        return ColoredBox(
          color: Colors.white,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            memCacheWidth: kIsWeb ? null : decodeWidth,
            fadeInDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 170),
            fadeOutDuration: Duration.zero,
            placeholder: (_, _) => const Glow(),
            errorWidget: (_, _, _) => placeholder,
          ),
        );
      },
    );
  }
}

class ProgressLabel extends StatelessWidget {
  const ProgressLabel(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Busy(),
        const SizedBox(width: 10),
        Flexible(child: Text(label)),
      ],
    ),
  );
}

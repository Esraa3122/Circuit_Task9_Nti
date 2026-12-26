import 'dart:async';

import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/style/loading.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/onboarding/view/screen/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.home});
  final Widget home;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;
  int stage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final asset in [
        heroImage,
        'assets/storefront/laptop.webp',
        'assets/storefront/smartwatch.webp',
      ]) {
        precacheImage(AssetImage(asset), context);
      }
    });
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => stage = Cash.welcomed ? 2 : 1);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300),
    child: switch (stage) {
      0 => const Scaffold(
        key: ValueKey('splash'),
        body: Center(
          child: Reveal(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Wordmark(size: 64), SizedBox(height: 20), Busy()],
            ),
          ),
        ),
      ),
      1 => OnboardingScreen(
        onDone: () async {
          try {
            await Cash.finishWelcome();
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Welcome preference could not be saved.'),
                ),
              );
            }
          }
          if (mounted) setState(() => stage = 2);
        },
      ),
      _ => widget.home,
    },
  );
}

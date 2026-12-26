import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final Future<void> Function() onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pages = PageController();
  int index = 0;
  bool leaving = false;
  static const slides = [
    (
      heroImage,
      'Find your next favorite',
      'Explore tech, fashion and everyday essentials.',
    ),
    (
      'assets/storefront/smartwatch.webp',
      'Keep your favorites',
      'Browse freely. Sign in to save favorites, use your bag and check out.',
    ),
    (
      'assets/storefront/laptop.webp',
      'Try a demo checkout',
      'Review your bag, test a payment and keep your receipt. No real charges.',
    ),
  ];

  Future<void> finish() async {
    if (leaving) return;
    setState(() => leaving = true);
    await widget.onDone();
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Wordmark()),
                    TextButton(onPressed: finish, child: const Text('Skip')),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView.builder(
                    controller: pages,
                    itemCount: slides.length,
                    onPageChanged: (v) => setState(() => index = v),
                    itemBuilder: (_, i) {
                      final slide = slides[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Glass(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Image.asset(
                                  slide.$1,
                                  alignment: i == 0
                                      ? const Alignment(.62, 0)
                                      : Alignment.center,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Flexible(
                                flex: 2,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slide.$2,
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700,
                                          height: 1.1,
                                          letterSpacing: -1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        slide.$3,
                                        style: const TextStyle(
                                          color: mist,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (var i = 0; i < slides.length; i++)
                      AnimatedContainer(
                        margin: const EdgeInsets.only(right: 5),
                        duration: const Duration(milliseconds: 190),
                        width: i == index ? 24 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == index ? lilac : Colors.white38,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: leaving
                          ? null
                          : () => index == slides.length - 1
                                ? finish()
                                : pages.nextPage(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 260),
                                    curve: Curves.easeOut,
                                  ),
                      child: Text(
                        index == slides.length - 1
                            ? 'Start shopping'
                            : 'Continue',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

class OutcomeIcon extends StatelessWidget {
  const OutcomeIcon({super.key, required this.success});
  final bool success;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    curve: Curves.easeOutBack,
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 520),
    builder: (_, v, child) => Transform.scale(scale: v, child: child),
    child: Icon(
      success ? Icons.check_circle_rounded : Icons.error_rounded,
      color: success
          ? const Color(0xff92ebcb)
          : Theme.of(context).colorScheme.error,
      size: success ? 82 : 34,
    ),
  );
}

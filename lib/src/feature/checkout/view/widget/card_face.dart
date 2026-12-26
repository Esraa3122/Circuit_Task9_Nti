import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';

class CardFace extends StatelessWidget {
  const CardFace({
    super.key,
    required this.name,
    required this.number,
    required this.expiry,
    required this.back,
  });
  final String name, number, expiry;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final raw = DemoPayment.digits(number);
    final end = raw.length >= 4 ? raw.substring(raw.length - 4) : '••••';
    const tone = Color(0xff281e39);
    const small = TextStyle(
      color: tone,
      fontSize: 11,
      letterSpacing: 1,
      fontWeight: FontWeight.w600,
    );
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 230),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: back
                ? const [Color(0xffb7a6e6), Color(0xffebcedc)]
                : const [
                    Color(0xffffd2c4),
                    Color(0xffd2baff),
                    Color(0xffab92da),
                  ],
          ),
        ),
        child: AspectRatio(
          aspectRatio: 1.92,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 365,
              height: 190,
              child: back
                  ? Column(
                      children: [
                        const SizedBox(height: 26),
                        Container(height: 42, color: tone),
                        const SizedBox(height: 16),
                        Container(
                          width: 315,
                          color: Colors.white70,
                          padding: const EdgeInsets.all(12),
                          child: const Text(
                            'CVV    •••',
                            textAlign: TextAlign.end,
                            style: small,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text('TEST CARD  /  CIRCUIT', style: small),
                      ],
                    )
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.memory_rounded, color: tone, size: 30),
                              SizedBox(width: 6),
                              Text(
                                'Circuit',
                                style: TextStyle(
                                  color: tone,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.9,
                                ),
                              ),
                              Spacer(),
                              Text('DEMO', style: small),
                              SizedBox(width: 8),
                              Icon(Icons.contactless_outlined, color: tone),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            '••••  ••••  ••••  $end',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2,
                              color: tone,
                            ),
                          ),
                          const Spacer(),
                          const Row(
                            children: [
                              Text('CARDHOLDER', style: small),
                              Spacer(),
                              Text('EXPIRES', style: small),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: small.copyWith(fontSize: 14),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Text(expiry, style: small.copyWith(fontSize: 14)),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

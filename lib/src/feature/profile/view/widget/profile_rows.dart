import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';

class ProfileField extends StatelessWidget {
  const ProfileField(this.icon, this.title, this.value, {super.key});
  final String title, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Icon(icon, size: 21, color: lilac),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: mist)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AccountStat extends StatelessWidget {
  const AccountStat(this.label, this.value, {super.key});
  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value?.toString() ?? '—',
          style: const TextStyle(
            color: peach,
            fontWeight: FontWeight.w700,
            fontSize: 21,
          ),
        ),
        FittedBox(
          child: Text(label, style: const TextStyle(fontSize: 12, color: mist)),
        ),
      ],
    ),
  );
}

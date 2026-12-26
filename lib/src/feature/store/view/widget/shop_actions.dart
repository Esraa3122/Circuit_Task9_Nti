import 'package:flutter/material.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

extension ShopActions on ShopCubit {
  Future<void> change(
    BuildContext context,
    ShopProduct p,
    ShopAction action,
  ) async {
    if (working) return;
    try {
      final msg = await apply(p, action);
      if (context.mounted) feedback(context, msg);
    } catch (e) {
      if (context.mounted) feedback(context, explain(e), error: true);
    }
  }
}

void feedback(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: Duration(milliseconds: error ? 3800 : 1500),
        backgroundColor: error
            ? const Color(0xff862d49)
            : const Color(0xff27584f),
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}

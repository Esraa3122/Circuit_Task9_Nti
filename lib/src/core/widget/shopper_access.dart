import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/feature/auth/view/screen/log_in_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

Future<bool> requireAccount(BuildContext context, String purpose) async {
  final shop = context.read<ShopCubit>();
  if (shop.user != null) return true;
  if (shop.working) return false;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => LogInScreen(purpose: purpose)));
  return context.mounted && shop.user != null;
}

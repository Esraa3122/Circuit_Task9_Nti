import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/orders/view/screen/orders_screen.dart';
import 'package:e_commerce_elect/src/feature/profile/view/screen/edit_profile_screen.dart';
import 'package:e_commerce_elect/src/feature/profile/view/widget/portrait.dart';
import 'package:e_commerce_elect/src/feature/profile/view/widget/profile_rows.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    final user = shop.user!;
    final profile = shop.profile;
    final name = profile.alias.isEmpty ? user.name : profile.alias;
    final phone = profile.mobile;
    void edit() {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EditProfileScreen(profile, user)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: InkWell(
            onTap: edit,
            borderRadius: BorderRadius.circular(64),
            child: Semantics(
              button: true,
              label: 'Change avatar',
              child: Stack(
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [peach, lilac]),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Portrait(profile.avatar, name, size: 90),
                    ),
                  ),
                  const Positioned(
                    bottom: 1,
                    right: 1,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: lilac,
                      child: Icon(Icons.edit_outlined, size: 17, color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 25),
        ),
        if (profile.alias.isNotEmpty && profile.alias != user.name)
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(color: mist),
          ),
        Center(
          child: TextButton(onPressed: edit, child: const Text('Edit profile')),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: ink.withValues(alpha: .44),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Row(
            children: [
              AccountStat(
                'Favorites',
                shop.favoritesError == null ? shop.favorites.length : null,
              ),
              AccountStat('In bag', shop.cartError == null ? shop.count : null),
              AccountStat('Orders', shop.orders.length),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ProfileField(Icons.alternate_email, 'Email address', user.email),
        ProfileField(
          Icons.phone_outlined,
          'Mobile',
          phone.isEmpty ? 'Not added' : phone,
        ),
        ProfileField(
          Icons.location_on_outlined,
          'City',
          profile.city.isEmpty ? 'Not added' : profile.city,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => showOrders(context),
          icon: const Icon(Icons.receipt_long),
          label: const Text('My orders'),
        ),
        TextButton(
          onPressed: shop.working
              ? null
              : () {
                  shop.logout();
                  Navigator.pop(context);
                  feedback(context, 'Signed out.');
                },
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}

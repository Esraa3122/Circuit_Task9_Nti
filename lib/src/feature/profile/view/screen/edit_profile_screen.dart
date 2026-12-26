import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';
import 'package:e_commerce_elect/src/feature/profile/view/widget/portrait.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/view/widget/shop_actions.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen(this.profile, this.user, {super.key});
  final Profile profile;
  final Shopper user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late int index = widget.profile.avatar;
  late String alias = widget.profile.alias,
      city = widget.profile.city,
      mobile = widget.profile.mobile;

  Future<void> save(ShopCubit shop) async {
    if (shop.working || !form.currentState!.validate()) return;
    form.currentState!.save();
    try {
      await shop.updateProfile(
        Profile(
          avatar: index,
          alias: alias,
          city: city,
          mobile: mobile,
          mobileCleared:
              mobile.isEmpty &&
              (widget.profile.mobile.isNotEmpty ||
                  widget.profile.mobileCleared),
        ),
      );
      if (mounted) {
        Navigator.pop(context);
        feedback(context, 'Profile saved on this device');
      }
    } catch (e) {
      if (mounted) feedback(context, explain(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    final user = widget.user;
    return PopScope(
      canPop: !shop.working,
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: Glass(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Portrait(
                              index,
                              user.name,
                              key: ValueKey(index),
                              size: 98,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Choose your avatar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (int i = -1; i < 4; i++)
                              AvatarChoice(
                                i,
                                name: user.name,
                                selected: i == index,
                                onTap: shop.working
                                    ? null
                                    : () => setState(() => index = i),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          initialValue: alias,
                          enabled: !shop.working,
                          maxLength: 36,
                          onSaved: (v) => alias = v!.trim(),
                          decoration: InputDecoration(
                            labelText: 'Display name',
                            hintText: user.name,
                            counterText: '',
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          initialValue: mobile,
                          enabled: !shop.working,
                          keyboardType: TextInputType.phone,
                          validator: (s) => s == null || s.trim().isEmpty
                              ? null
                              : MyValidators.phoneValidator(s),
                          onSaved: (v) => mobile = MyValidators.mobile(v!),
                          decoration: const InputDecoration(
                            labelText: 'Mobile (optional)',
                            hintText: '01000000000',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          initialValue: city,
                          enabled: !shop.working,
                          maxLength: 50,
                          onSaved: (v) => city = v!.trim(),
                          decoration: const InputDecoration(
                            labelText: 'City (optional)',
                            counterText: '',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Use test details only. Changes stay on this device. Your sign-in details stay the same.',
                          style: TextStyle(color: mist, fontSize: 13),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: shop.working ? null : () => save(shop),
                          child: shop.working
                              ? const ProgressLabel('Saving…')
                              : const Text('Save changes'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

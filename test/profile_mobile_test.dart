import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

import 'shopping_actions_test.dart' show ShoppingApi;
import 'storefront_test.dart' show launch, press;

class AccountApi extends ShoppingApi {
  AccountApi({this.remote, this.reject = false}) : super([]);
  final String? remote;
  final bool reject;

  @override
  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async {
    if (reject) throw const ShopError('Rejected');
    return Shopper(name ?? 'Demo', email, 'demo-token', phone: remote);
  }
}

void main() {
  const email = 'demo@example.com';
  const mobile = '01000000000';
  late Map<String, String> disk;
  late CatalogSelections storage;
  setUp(() {
    disk = {};
    storage = CatalogSelections((k) => disk[k], (k, v) async {
      disk[k] = v;
      return true;
    });
  });

  ShopCubit create({AccountApi? api, CatalogSelections? store}) {
    final cubit = ShopCubit(
      api: api ?? AccountApi(),
      storage: store ?? storage,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test(
    'signup uses the submitted number even if the API omits it on subsequent logins',
    () async {
      final first = create();
      await first.signIn(
        email,
        'demo-secret',
        name: 'Demo',
        phone: '+٢٠ ١٠٠٠٠٠٠٠٠٠',
      );
      expect(first.profile.mobile, mobile);
      first.logout();
      expect(first.profile.mobile, isEmpty);
      final second = create();
      await second.signIn('other@example.com', 'demo-secret');
      expect(second.profile.mobile, isEmpty);
      second.logout();
      await second.signIn(email.toUpperCase(), 'demo-secret');
      expect(second.profile.mobile, mobile);
      expect(disk.values.join(), isNot(contains('demo-secret')));
      expect(disk.values.join(), isNot(contains('demo-token')));
    },
  );

  test(
    'legacy profile can be filled from the API without losing edits or resurrecting deleted numbers',
    () async {
      final shop = create(api: AccountApi(remote: mobile));
      await storage.update(
        email,
        profile: const Profile(avatar: 2, alias: 'Test', city: 'Cairo'),
      );
      await shop.signIn(email, 'pass');
      expect(shop.profile.mobile, mobile);
      expect(shop.profile.city, 'Cairo');
      expect(shop.profile.alias, 'Test');
      expect(shop.profile.avatar, 2);
      await shop.updateProfile(const Profile(mobile: '01100000000'));
      shop.logout();
      await shop.signIn(email, 'pass');
      expect(shop.profile.mobile, '01100000000');
      await shop.updateProfile(const Profile(mobileCleared: true));
      shop.logout();
      await shop.signIn(email, 'pass');
      expect(shop.profile.mobile, isEmpty);
    },
  );

  test('failed signup never writes a mobile number', () async {
    final shop = create(api: AccountApi(reject: true));
    await expectLater(
      shop.signIn(email, 'pass', name: 'Demo', phone: mobile),
      throwsA(isA<ShopError>()),
    );
    expect(disk, isEmpty);
    expect(shop.user, isNull);
  });

  test('storage failure keeps the account open and warns the user', () async {
    final shop = create(
      store: CatalogSelections((_) => null, (_, _) async => false),
    );
    await shop.signIn(email, 'pass', name: 'Demo', phone: mobile);
    expect(shop.user, isNotNull);
    expect(shop.profile.mobile, mobile);
    expect(shop.state.mobileSaveFailed, isTrue);
    expect(shop.working, isFalse);
  });

  testWidgets(
    'profile and the editable field show the same value, including after changing the avatar',
    (t) async {
      final shop = create();
      await shop.signIn(email, 'pass', name: 'Demo', phone: mobile);
      await launch(t, shop: shop, width: 320);
      await press(t, find.byTooltip('Account'));
      expect(find.text(mobile), findsOneWidget);
      await press(t, find.text('Edit profile'));
      final field = find.byType(TextFormField).at(1);
      expect(t.widget<TextFormField>(field).initialValue, mobile);
      await press(t, find.byTooltip('Lilac scarf'));
      await press(t, find.text('Save changes'));
      expect(shop.profile.mobile, mobile);
      await press(t, find.text('Edit profile'));
      await t.enterText(field, '');
      await press(t, find.text('Save changes'));
      expect(shop.profile.mobile, isEmpty);
      expect(shop.profile.mobileCleared, isTrue);
    },
  );
}

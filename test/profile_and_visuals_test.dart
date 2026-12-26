import 'dart:async';
import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/screen/home_screen.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

import 'shopping_actions_test.dart' show ShoppingApi;
import 'storefront_test.dart' show launch, press, SampleCatalog;

class WaitingCatalog extends DataHome {
  final pending = Completer<CollectionResult>();

  @override
  Future<CollectionResult> load() => pending.future;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Cash.init();
  });
  test('four bundled animations decode with moving layers', () async {
    for (final file in ['orders', 'bag', 'favorites', 'search']) {
      final composition = await LottieComposition.fromBytes(
        await File('assets/storefront/$file.json').readAsBytes(),
      );
      expect(composition.duration.inMilliseconds, greaterThan(1000));
      expect(composition.layers.length, greaterThan(4));
    }
  });
  test(
    'account profile persists alongside receipts, isolated from guests and other shoppers',
    () async {
      final disk = <String, String>{};
      final storage = CatalogSelections((k) => disk[k], (k, v) async {
        disk[k] = v;
        return true;
      });
      final shop = ShopCubit(api: ShoppingApi([]), storage: storage);
      const p = Profile(avatar: 3, alias: 'Drew', city: 'Cairo');
      await expectLater(shop.updateProfile(p), throwsA(isA<ShopError>()));
      await shop.signIn('a@example.com', 'demo');
      await storage.update(
        shop.owner,
        orders: [Receipt('R1', [], DateTime(2026))],
      );
      await shop.updateProfile(p);
      expect(shop.orders.single.id, 'R1');
      await storage.update(shop.owner, orders: []);
      shop.logout();
      expect(shop.profile.avatar, -1);
      await shop.signIn('b@example.com', 'demo');
      expect(shop.profile.alias, isEmpty);
      await shop.updateProfile(const Profile(avatar: 2));
      shop.logout();
      await shop.signIn('a@example.com', 'demo');
      expect(shop.profile.toJson(), p.toJson());
    },
  );
  testWidgets('profile edit and reset at 320 logical pixels', (t) async {
    final shop = ShopCubit(api: ShoppingApi([]));
    await shop.signIn('shopper@example.com', 'demo');
    await launch(t, shop: shop, width: 320);
    await press(t, find.byTooltip('Account'));
    await press(t, find.text('Edit profile'));
    await press(t, find.byTooltip('Lilac scarf'));
    await t.enterText(find.byType(TextFormField).first, 'Jasmine');
    await t.enterText(find.byType(TextFormField).at(1), '123');
    await press(t, find.text('Save changes'));
    expect(shop.profile.avatar, -1);
    await t.enterText(find.byType(TextFormField).at(1), '٠١٠٠٠٠٠٠٠٠٠');
    await t.enterText(find.byType(TextFormField).last, 'Cairo');
    await press(t, find.text('Save changes'));
    expect(shop.profile.avatar, 1);
    expect(find.text('Jasmine'), findsOneWidget);
    expect(find.text('01000000000'), findsOneWidget);
    expect(find.text('Cairo'), findsOneWidget);
    await press(t, find.text('Edit profile'));
    await press(t, find.byTooltip('Initial'));
    await press(t, find.text('Save changes'));
    expect(shop.profile.avatar, -1);
  });
  testWidgets('catalog placeholder gives way to swipeable products', (t) async {
    final catalog = WaitingCatalog();
    await t.pumpWidget(
      BlocProvider<ShopCubit>.value(
        value: ShopCubit(),
        child: MaterialApp(home: HomeScreen(catalog: catalog)),
      ),
    );
    expect(find.byType(Shimmer), findsOneWidget);
    catalog.pending.complete(await SampleCatalog().load());
    await t.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    await t.drag(find.byType(CarouselSlider), const Offset(-630, 0));
    await t.pumpAndSettle();
    expect(find.text('View product'), findsWidgets);
  });
}

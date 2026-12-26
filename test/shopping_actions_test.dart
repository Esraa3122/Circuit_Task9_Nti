import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

import 'storefront_test.dart' show launch, SampleCatalog, press;

class ShoppingApi extends RouteApi {
  ShoppingApi(this.items);
  final List<ShopProduct> items;
  final lines = <String, BagLine>{};
  final saved = <String>{};
  String? lastPhone;

  @override
  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async {
    lastPhone = phone;
    return Shopper(name ?? 'Test', email, 'valid');
  }

  @override
  Future<List<BagLine>> cart(
    Shopper user, {
    String method = 'GET',
    String? id,
    int? count,
  }) async {
    if (method == 'POST' || method == 'PUT') {
      lines[id!] = BagLine(items.firstWhere((p) => p.id == id), count ?? 1);
    }
    if (method == 'DELETE') {
      if (id == null) {
        lines.clear();
      } else {
        lines.remove(id);
      }
    }
    return lines.values.toList();
  }

  @override
  Future<List<ShopProduct>> wishlist(Shopper shopper) async =>
      items.where((p) => saved.contains(p.id)).toList();

  @override
  Future<List<String>> setFavorite(
    Shopper shopper,
    String id, {
    required bool save,
  }) async {
    if (save) {
      saved.add(id);
    } else {
      saved.remove(id);
    }
    return saved.toList();
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Cash.init();
  });
  late ShoppingApi api;
  late ShopCubit shop;
  setUp(() async {
    api = ShoppingApi((await SampleCatalog().load()).products);
    shop = ShopCubit(api: api);
  });
  testWidgets('guest prompts for account and cancellation writes nothing', (
    t,
  ) async {
    await launch(t, shop: shop);
    expect(find.byTooltip('My orders'), findsNothing);
    for (final control in [find.text('Favorites'), find.text('Bag')]) {
      await press(t, control);
      expect(find.text('Welcome back'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
    }
    await press(t, find.text('Explore headphones'));
    await press(t, find.text('Add to bag'));
    expect(find.text('Welcome back'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(shop.user, isNull);
    expect(api.lines, isEmpty);
    expect(api.saved, isEmpty);
  });
  testWidgets(
    'guest favorite resumes exactly once after signup with Egyptian digits',
    (t) async {
      await launch(t, shop: shop);
      await press(t, find.text('Explore headphones'));
      await press(t, find.byTooltip('Save ${api.items.first.name}'));
      await press(t, find.text('New to Circuit? Create an account'));
      final fields = find.byType(TextFormField);
      const values = [
        'Demo Shopper',
        '+٢٠ ١٠٠٠٠٠٠٠٠٠',
        'test@example.com',
        'Password9',
        'Password9',
      ];
      for (var i = 0; i < values.length; i++) {
        await t.enterText(fields.at(i), values[i]);
      }
      await press(t, find.text('Create account'));
      expect(api.lastPhone, '01000000000');
      expect(shop.user, isNotNull);
      expect(api.saved, {api.items.first.id});
      expect(find.byTooltip('Unsave ${api.items.first.name}'), findsOneWidget);
    },
  );

  testWidgets('every sample can be saved and added from search', (t) async {
    await shop.signIn('test@example.com', 'demo');
    await launch(t, shop: shop, width: 1024);
    final products = (await SampleCatalog().load()).products;
    for (final p in products) {
      await t.enterText(find.byType(TextField), p.name);
      await t.pumpAndSettle();
      await press(t, find.byTooltip('Save ${p.name}'));
      await press(t, find.byTooltip('Add ${p.name} to bag'));
    }
    expect(shop.favorites.length, products.length);
    expect(shop.bag.length, products.length);
  });
  testWidgets('review, decline, approve and open receipt', (t) async {
    await shop.signIn('test@example.com', 'demo');
    await launch(t, shop: shop);
    await press(t, find.text('Explore headphones'));
    await press(t, find.text('Add to bag'));
    await t.pageBack();
    await t.pumpAndSettle();
    await press(t, find.text('Bag'));
    await press(t, find.textContaining('Checkout'));
    await t.enterText(find.byType(TextFormField), '12 Test Street');
    await t.pumpAndSettle();
    await press(t, find.text('Credit or debit card'));
    await press(t, find.text('Fill demo card'));
    await t.enterText(find.byType(TextFormField).at(1), '4000000000000002');
    await press(t, find.textContaining('Pay EGP'));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.textContaining('Demo payment declined'), findsOneWidget);
    expect(shop.bag, hasLength(1));
    expect(shop.orders, isEmpty);
    await press(t, find.text('Fill demo card'));
    await press(t, find.textContaining('Pay EGP'));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('Order confirmed'), findsOneWidget);
    expect(shop.bag, isEmpty);
    await press(t, find.text('Continue shopping'));
    await press(t, find.byTooltip('My orders'));
    expect(find.text(shop.orders.single.id), findsOneWidget);
  });
}

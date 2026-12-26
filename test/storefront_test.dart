import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce_elect/my_app.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/home/view/screen/home_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class SampleCatalog extends DataHome {
  @override
  Future<CollectionResult> load() async {
    final rows =
        jsonDecode(File('assets/storefront/catalog.json').readAsStringSync())
            as List;
    return (
      products: [
        for (final m in rows)
          StoreProduct.fromJson({
            ...Map<String, dynamic>.from(m),
            'imageCover': '',
          }),
      ],
      offline: false,
    );
  }
}

Future<void> launch(
  WidgetTester t, {
  ShopCubit? shop,
  bool welcomed = true,
  double width = 390,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, 844);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'circuit.welcomed': welcomed});
  await Cash.init();
  await t.pumpWidget(
    shop == null
        ? MyApp(catalog: SampleCatalog())
        : BlocProvider<ShopCubit>.value(
            value: shop,
            child: MaterialApp(
              theme: storeTheme(),
              home: HomeScreen(catalog: SampleCatalog()),
            ),
          ),
  );
  await t.pump(const Duration(seconds: 1));
  await t.pumpAndSettle();
}

Future<void> press(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('classic featured tiles preserve the API item on tap', (t) async {
    await launch(t);
    final items = (await SampleCatalog().load()).products;
    final ordered = featuredOrder(items);
    expect(ordered.map((p) => p.id), unorderedEquals(items.map((p) => p.id)));
    expect(ordered.first.name, contains('EOS M50'));
    expect(ordered[1].name, contains('Victus'));
    expect(find.byTooltip('Account'), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Victus 16 Laptop'), findsOneWidget);
    await press(t, find.text('EOS M50 Mark II'));
    expect(find.text(ordered.first.name), findsOneWidget);
    expect(find.byTooltip('Save ${ordered.first.name}'), findsOneWidget);
  });
  testWidgets('onboarding remembers completion', (t) async {
    await launch(t, welcomed: false);
    expect(find.text('Find your next favorite'), findsOneWidget);
    await press(t, find.text('Continue'));
    await press(t, find.text('Continue'));
    await press(t, find.text('Start shopping'));
    expect(Cash.welcomed, isTrue);
  });
  for (final width in [320.0, 390.0, 1024.0]) {
    testWidgets('search and filters at $width', (t) async {
      await launch(t, width: width);
      await t.enterText(find.byType(TextField), 'WH-CH510');
      await t.pumpAndSettle();
      expect(
        find.text('WH-CH510 Wireless On-Ear Bluetooth Headphones Black'),
        findsOneWidget,
      );
      await press(t, find.text("Men's Fashion"));
      expect(find.text('No matching products'), findsOneWidget);
    });
  }
  testWidgets('auth form validates, supports Route fields', (t) async {
    await launch(t);
    await press(t, find.byTooltip('Account'));
    await press(t, find.text('Sign in'));
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await press(t, find.text('New to Circuit? Create an account'));
    expect(find.text('Confirm password'), findsOneWidget);
    expect(find.text('National ID'), findsNothing);
  });
}

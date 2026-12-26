import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/screen/checkout_screen.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

import 'shopping_actions_test.dart' show ShoppingApi;
import 'storefront_test.dart' show press, SampleCatalog;

void main() {
  test(
    'demo input is allowlisted and expiry stays valid through month end',
    () {
      final now = DateTime(2026, 12, 31);
      expect(DemoPayment.checkExpiry('12/26', now: now), isNull);
      for (final expiry in ['11/26', '13/35', '00/29', '01/20', '9/28']) {
        expect(DemoPayment.checkExpiry(expiry, now: now), isNotNull);
      }
      expect(DemoPayment.checkCode('111'), isNotNull);
      expect(DemoPayment.checkCard('1111 1111 1111 1111'), isNotNull);
      expect(DemoPayment.checkHolder(''), isNotNull);
      expect(DemoPayment.checkHolder('اسم تجريبي'), isNull);
      expect(DemoPayment.wallet('٠١٠٠٠٠٠٠٠٠١').rejected, isTrue);
      expect(() => DemoPayment.wallet('01234567890'), throwsFormatException);
      expect(
        () => DemoPayment.card(
          number: '1111111111111111',
          holder: 'Demo Name',
          expiry: '12/40',
          code: '123',
        ),
        throwsFormatException,
      );
    },
  );
  test('old receipt remains readable', () {
    final r = Receipt.fromMap({'id': 'A', 'lines': [], 'date': '2026-01-01'});
    expect(r.method, PaymentMethod.card);
    expect(r.paymentLabel, contains('Paid in simulation'));
  });
  late ShopCubit shop;
  late Map<String, String> store;

  Future<void> start(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 690);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    store = {};
    final items = (await SampleCatalog().load()).products;
    shop = ShopCubit(
      api: ShoppingApi(items),
      storage: CatalogSelections((k) => store[k], (k, v) async {
        store[k] = v;
        return true;
      }),
    );
    await shop.signIn('demo@example.com', 'test');
    await shop.apply(items.first, ShopAction.add);
    await t.pumpWidget(
      BlocProvider<ShopCubit>.value(
        value: shop,
        child: MaterialApp(theme: storeTheme(), home: const CheckoutScreen()),
      ),
    );
    await t.enterText(find.byType(TextFormField).first, '12 Demo Street');
    await t.pumpAndSettle();
  }

  testWidgets('cash order stays due and only stores the receipt', (t) async {
    await start(t);
    await press(t, find.textContaining('Place order ·'));
    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.textContaining('Due on delivery'), findsOneWidget);
    expect(shop.orders.single.method, PaymentMethod.cash);
    expect(shop.bag, isEmpty);
    expect(store.values.single, isNot(contains('12 Demo Street')));
  });
  testWidgets('wallet cancel, rejection, retry and history', (t) async {
    await start(t);
    await press(t, find.text('Mobile wallet'));
    await t.enterText(find.byType(TextFormField).last, '01000000001');
    await press(t, find.textContaining('Pay EGP'));
    await press(t, find.text('Cancel'));
    expect(shop.bag, hasLength(1));
    await press(t, find.textContaining('Pay EGP'));
    await press(t, find.text('Confirm payment'));
    expect(find.textContaining('Demo payment declined'), findsOneWidget);
    expect(shop.orders, isEmpty);
    expect(shop.bag, hasLength(1));
    await press(t, find.text('Fill demo wallet'));
    await press(t, find.textContaining('Pay EGP'));
    await press(t, find.text('Confirm payment'));
    expect(find.text('Order confirmed'), findsOneWidget);
    expect(shop.orders.single.method, PaymentMethod.wallet);
    expect(store.values.single, isNot(contains('0100000000')));
    await press(t, find.text('My orders'));
    await press(t, find.text(shop.orders.single.id));
    expect(
      find.textContaining('Mobile wallet · Paid in simulation'),
      findsOneWidget,
    );
  });
  testWidgets(
    'card inputs validated, cleared on switch and never sent to preferences',
    (t) async {
      await start(t);
      await press(t, find.text('Credit or debit card'));
      await press(t, find.textContaining('Pay EGP'));
      expect(find.text('Use a demo card shown above.'), findsOneWidget);
      expect(shop.bag, hasLength(1));
      await press(t, find.text('Fill demo card'));
      await press(t, find.text('Mobile wallet'));
      await press(t, find.text('Credit or debit card'));
      expect(
        t.widget<EditableText>(find.byType(EditableText).at(1)).controller.text,
        isEmpty,
      );
      await press(t, find.text('Fill demo card'));
      await press(t, find.textContaining('Pay EGP'));
      expect(shop.orders.single.method, PaymentMethod.card);
      final order = jsonDecode(store.values.single)['orders'].single as Map;
      expect(order.keys, unorderedEquals(['id', 'date', 'method', 'lines']));
      expect(store.values.single, isNot(contains('4242 4242')));
      expect(store.values.single, isNot(contains('Demo Shopper')));
    },
  );
}

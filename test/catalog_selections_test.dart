import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

void main() {
  const p = ShopProduct(id: 'id', name: 'Test', price: 20, image: '');
  test(
    'guest cannot use old local state or submit an order even outside UI',
    () async {
      final disk = <String, String>{};
      final storage = CatalogSelections((k) => disk[k], (k, v) async {
        disk[k] = v;
        return true;
      });
      await storage.update('guest', saved: [p], bag: [BagLine(p, 1)]);
      final shop = ShopCubit(storage: storage);
      expect(shop.bag, isEmpty);
      expect(shop.favorites, isEmpty);
      expect(shop.orders, isEmpty);
      for (final op in ShopAction.values) {
        await expectLater(shop.apply(p, op), throwsA(isA<ShopError>()));
      }
      await expectLater(
        shop.checkout(payment: const DemoPayment.cash()),
        throwsA(isA<ShopError>()),
      );
      expect(storage.orders('guest'), isEmpty);
      expect(shop.working, isFalse);
    },
  );
  test('mobile formats are normalized and malformed numbers are rejected', () {
    for (final n in [
      '01000000000',
      '٠١٠٠٠٠٠٠٠٠٠',
      '+20 100 000 0000',
      '00201000000000',
      '۲۰ ۱۰۰۰۰۰۰۰۰۰',
    ]) {
      expect(MyValidators.mobile(n), '01000000000');
      expect(MyValidators.phoneValidator(n), isNull);
    }
    expect(MyValidators.phoneValidator('1234'), isNotNull);
  });
}

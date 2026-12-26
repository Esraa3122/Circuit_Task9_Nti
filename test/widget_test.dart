import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/data/data_cart.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

const product = ShopProduct(id: 'a', name: 'Test', image: '', price: 100);

class FakeApi extends RouteApi {
  @override
  Future<List<ShopProduct>> wishlist(Shopper shopper) async => [];
  List<BagLine> lines = [];
  bool fail = false;

  @override
  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async => Shopper('Test', email, 'test-token');

  @override
  Future<List<BagLine>> cart(
    Shopper user, {
    String method = 'GET',
    String? id,
    int? count,
  }) async {
    if (fail) throw const ShopError('offline');
    if (method == 'DELETE') {
      lines = [];
    }
    if (method == 'POST' || method == 'PUT') {
      lines = [BagLine(product, count ?? 1)];
    }
    return List.of(lines);
  }
}

void main() {
  test('v2 cart uses server line price and count', () {
    final parsed = DataCart.parseCart({
      'status': 'success',
      'data': {
        'products': [
          {
            'price': 100,
            'count': 3,
            'product': {'_id': 'a', 'title': 'Test', 'price': 125},
          },
        ],
      },
    });
    expect(parsed.single.totalPrice, 300);
  });
  test(
    'account cart, retry, changed totals, approved receipt and guest isolation',
    () async {
      final disk = <String, String>{};
      final api = FakeApi();
      final shop = ShopCubit(
        api: api,
        storage: CatalogSelections((k) => disk[k], (k, v) async {
          disk[k] = v;
          return true;
        }),
      );
      await shop.signIn('test@example.com', 'temporary');
      expect(shop.favorites, isEmpty);
      expect(shop.bag, isEmpty);
      await shop.apply(product, ShopAction.add);
      await shop.apply(product, ShopAction.add);
      expect(shop.total, 200);
      api.fail = true;
      await expectLater(
        shop.apply(product, ShopAction.remove),
        throwsA(isA<ShopError>()),
      );
      expect(shop.cartError, 'offline');
      expect(shop.count, 2);
      api.fail = false;
      await shop.refresh();
      expect(shop.cartError, isNull);
      api.lines = [BagLine(product, 4)];
      await expectLater(
        shop.checkout(payment: const DemoPayment.cash()),
        throwsA(isA<ShopError>()),
      );
      expect(shop.total, 400);
      expect(shop.orders, isEmpty);
      final paid = await shop.checkout(payment: const DemoPayment.cash());
      expect(paid.total, 400);
      expect(shop.orders.single.id, paid.id);
      expect(api.lines, isEmpty);
      shop.logout();
      expect(shop.saved('a'), isFalse);
      expect(shop.count, 0);
      expect(shop.orders, isEmpty);
    },
  );
}

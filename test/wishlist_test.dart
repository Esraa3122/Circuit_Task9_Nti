import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/fav/view/screen/fav_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

const item = ShopProduct(id: '42', name: 'Camera', image: '', price: 200);

class MemoryApi extends RouteApi {
  bool offline = false;
  final saved = <String, Map<String, ShopProduct>>{};

  @override
  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) async => Shopper('Test', email, 'demo');

  @override
  Future<List<BagLine>> cart(
    Shopper user, {
    String method = 'GET',
    String? id,
    int? count,
  }) async => [];

  @override
  Future<List<ShopProduct>> wishlist(Shopper shopper) async {
    if (offline) throw const ShopError('Connection lost');
    return saved[shopper.email]?.values.toList() ?? [];
  }

  @override
  Future<List<String>> setFavorite(
    Shopper shopper,
    String id, {
    required bool save,
  }) async {
    if (offline) throw const ShopError('Connection lost');
    final list = saved[shopper.email] ??= {};
    if (save) {
      list[id] = item;
    } else {
      list.remove(id);
    }
    return list.keys.toList();
  }
}

void main() {
  late MemoryApi api;
  late ShopCubit shop;
  late Map<String, String> disk;
  setUp(() {
    disk = {};
    api = MemoryApi();
    shop = ShopCubit(
      api: api,
      storage: CatalogSelections((k) => disk[k], (k, v) async {
        disk[k] = v;
        return true;
      }),
    );
  });
  test(
    'GET returns records, POST and DELETE return IDs and require token',
    () async {
      final dio = Dio();
      const user = Shopper('A', 'a@example.com', 'token-a');
      final calls = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (r, h) {
            calls.add(r);
            h.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: r,
                statusCode: 200,
                data: {
                  'status': 'success',
                  'data': switch (r.method) {
                    'GET' => [
                      {
                        '_id': '42',
                        'title': 'Camera',
                        'price': 200,
                        'imageCover': '',
                      },
                    ],
                    'POST' => ['42'],
                    _ => [],
                  },
                },
              ),
            );
          },
        ),
      );
      final service = RouteApi(client: dio);
      expect(await service.setFavorite(user, '42', save: true), ['42']);
      expect((await service.wishlist(user)).single.name, 'Camera');
      expect(await service.setFavorite(user, '42', save: false), isEmpty);
      expect(calls.map((r) => r.method), ['POST', 'GET', 'DELETE']);
      expect(calls.first.data, {'productId': '42'});
      expect(calls[1].path, '$baseUrl/v1/wishlist');
      expect(calls.last.path, '$baseUrl/v1/wishlist/42');
      expect(calls.every((r) => r.headers['token'] == 'token-a'), isTrue);
    },
  );
  test(
    'account list reloads after login, with no guest or other user leakage',
    () async {
      await expectLater(
        shop.apply(item, ShopAction.save),
        throwsA(isA<ShopError>()),
      );
      await shop.signIn('alice@example.com', 'demo');
      expect(shop.favorites, isEmpty);
      await shop.apply(item, ShopAction.save);
      expect(disk, isEmpty);
      shop.logout();
      expect(shop.saved('42'), isFalse);
      await shop.signIn('bob@example.com', 'demo');
      expect(shop.saved('42'), isFalse);
      shop.logout();
      await shop.signIn('alice@example.com', 'demo');
      expect(shop.saved('42'), isTrue);
      await shop.apply(item, ShopAction.save);
      expect(api.saved['alice@example.com'], isEmpty);
      shop.logout();
      expect(shop.saved('42'), isFalse);
    },
  );
  test('failed write does not change a heart or block cart actions', () async {
    await shop.signIn('alice@example.com', 'demo');
    await shop.apply(item, ShopAction.save);
    api.offline = true;
    await expectLater(
      shop.apply(item, ShopAction.save),
      throwsA(isA<ShopError>()),
    );
    expect(shop.saved('42'), isTrue);
    expect(shop.favoritesError, isNotNull);
    expect(shop.cartError, isNull);
    expect(shop.working, isFalse);
    api.offline = false;
    await shop.refreshFavorites();
    expect(shop.favoritesError, isNull);
  });
  testWidgets('offline favorites retry and unsave from the account screen', (
    t,
  ) async {
    api.offline = true;
    await shop.signIn('alice@example.com', 'demo');
    await t.pumpWidget(
      BlocProvider<ShopCubit>.value(
        value: shop,
        child: MaterialApp(
          home: Scaffold(body: FavScreen(onBrowse: () {})),
        ),
      ),
    );
    expect(find.text('Connection lost'), findsOneWidget);
    api.offline = false;
    api.saved['alice@example.com'] = {'42': item};
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Camera'), findsOneWidget);
    await t.tap(find.byTooltip('Unsave Camera'));
    await t.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
    expect(api.saved['alice@example.com'], isEmpty);
  });
}

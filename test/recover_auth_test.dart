import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

import 'storefront_test.dart' show launch, press;

void main() {
  for (final reason in ['DNS', 'UPSTREAM', 'TLS', 'FORMAT', 'TIMEOUT']) {
    test('preview reports $reason without echoing submitted data', () async {
      final client = Dio();
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            h.reject(
              DioException(
                requestOptions: o,
                response: Response(
                  requestOptions: o,
                  statusCode: 502,
                  data: {'circuitError': reason, 'debug': 'sensitive'},
                ),
              ),
            );
          },
        ),
      );
      await expectLater(
        RouteApi(client: client).authenticate(
          'demo@example.com',
          'example123',
          name: 'Demo',
          phone: '01000000000',
        ),
        throwsA(
          isA<CheckSignIn>().having(
            (e) => e.message,
            'diagnostic',
            allOf(contains('[$reason]'), isNot(contains('sensitive'))),
          ),
        ),
      );
    });
  }
  testWidgets(
    'lost signup response requires an explicit sign-in and resumes exactly one favorite',
    (t) async {
      final requests = <String>[];
      final client = Dio();
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final path = options.uri.path;
            requests.add('${options.method} $path');
            if (path.endsWith('/signup')) {
              handler.reject(
                DioException.receiveTimeout(
                  requestOptions: options,
                  timeout: const Duration(seconds: 30),
                ),
              );
              return;
            }
            final body = <String, dynamic>{'status': 'success'};
            if (path.endsWith('/signin')) {
              expect(options.data, {
                'email': 'demo@example.com',
                'password': 'example123',
              });
              body['token'] = 'demo';
            } else if (path.endsWith('/cart')) {
              body['data'] = {'products': []};
            } else {
              body['data'] = options.method == 'POST'
                  ? [options.data['productId']]
                  : [];
            }
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: body),
            );
          },
        ),
      );
      final shop = ShopCubit(api: RouteApi(client: client));
      await launch(t, shop: shop);
      await press(
        t,
        find.byTooltip(
          'Save EOS M50 Mark II Mirrorless Digital Camera With 15-45mm Lens Black',
        ),
      );
      await press(t, find.text('New to Circuit? Create an account'));
      final fields = find.byType(TextFormField);
      final values = [
        'Demo User',
        '01000000000',
        'demo@example.com',
        'example123',
        'example123',
      ];
      for (var i = 0; i < values.length; i++) {
        await t.enterText(fields.at(i), values[i]);
      }
      await press(t, find.text('Create account'));
      expect(find.textContaining('[TIMEOUT]'), findsOneWidget);
      expect(shop.user, isNull);
      expect(requests, ['POST /api/v1/auth/signup']);
      await press(t, find.text('Check with sign-in'));
      expect(shop.user, isNotNull);
      expect(shop.profile.mobile, '01000000000');
      expect(shop.favorites, hasLength(1));
      expect(requests.where((r) => r.endsWith('/signup')), hasLength(1));
      expect(requests.where((r) => r.endsWith('/signin')), hasLength(1));
      expect(requests.where((r) => r == 'POST /api/v1/wishlist'), hasLength(1));
    },
  );
}

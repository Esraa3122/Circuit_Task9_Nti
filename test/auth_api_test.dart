import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

void main() {
  for (final example in [
    (
      400,
      {
        'message': 'fail',
        'errors': {'param': 'phone', 'msg': 'accept only egypt phone numbers'},
      },
      'Mobile rejected',
    ),
    (400, {'message': 'Account Already Exists'}, 'already registered'),
    (409, {'message': 'duplicate'}, 'already registered'),
    (
      400,
      {
        'message': 'fail',
        'errors': [
          {'path': 'email', 'msg': 'Invalid email'},
        ],
      },
      'Email rejected',
    ),
  ]) {
    test('registration shows ${example.$3} for HTTP ${example.$1}', () async {
      final client = Dio();
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: example.$1,
                  data: example.$2,
                ),
              ),
            );
          },
        ),
      );
      await expectLater(
        RouteApi(client: client).authenticate(
          'a@example.com',
          'example123',
          name: 'Example',
          phone: '01000000000',
        ),
        throwsA(
          isA<ShopError>().having(
            (e) => e.message,
            'message',
            contains(example.$3),
          ),
        ),
      );
    });
  }
  test(
    'signup success without token requires a valid login before granting access',
    () async {
      final client = Dio();
      final calls = <String>[];
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls.add(options.path);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'message': 'success'},
              ),
            );
          },
        ),
      );
      await expectLater(
        RouteApi(client: client).authenticate(
          'a@example.com',
          'example123',
          name: 'Example',
          phone: '01000000000',
        ),
        throwsA(isA<ShopError>()),
      );
      expect(calls, ['$baseUrl/v1/auth/signup', '$baseUrl/v1/auth/signin']);
    },
  );
}

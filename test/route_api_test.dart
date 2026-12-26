import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'follows all product pages and keeps distinct IDs for identical names',
    () async {
      final dio = Dio();
      final requests = <int>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(request.path, DataHome.endpoint);
            final page = request.queryParameters['page'] as int;
            requests.add(page);
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'metadata': {'numberOfPages': 2},
                  'data': [
                    for (
                      int i = (page - 1) * 50;
                      i < (page == 1 ? 50 : 56);
                      i++
                    )
                      {
                        '_id': 'item-$i',
                        'title': 'Same title',
                        'price': i + 10,
                        'quantity': 1,
                        'imageCover': '',
                        'category': {'name': 'Fashion'},
                      },
                  ],
                },
              ),
            );
          },
        ),
      );
      final result = await DataHome(client: dio).load();
      expect(result.offline, isFalse);
      expect(requests, [1, 2]);
      expect(result.products.map((p) => p.id).toSet(), hasLength(56));
    },
  );
  test('network failure returns a clearly marked snapshot', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) => h.reject(
          DioException.connectionTimeout(
            timeout: const Duration(seconds: 2),
            requestOptions: r,
          ),
        ),
      ),
    );
    final result = await DataHome(client: dio).load();
    expect(result.offline, isTrue);
    expect(result.products, isNotEmpty);
  });
  test('Route signup, signin and v2 cart request bodies', () async {
    final dio = Dio();
    final calls = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          calls.add(r);
          h.resolve(
            Response(
              requestOptions: r,
              statusCode: 200,
              data: r.path.contains('/auth/')
                  ? {
                      'user': {'email': 'test@example.com', 'name': 'Test'},
                      'token': 'demo',
                    }
                  : {
                      'status': 'success',
                      'data': {'products': []},
                    },
            ),
          );
        },
      ),
    );
    final api = RouteApi(client: dio);
    await api.authenticate(
      'test@example.com',
      'placeholder',
      name: 'Test',
      phone: '01000000000',
    );
    final user = await api.authenticate('test@example.com', 'placeholder');
    await api.cart(user, method: 'POST', id: 'a');
    await api.cart(user, method: 'PUT', id: 'a', count: 3);
    await api.cart(user, method: 'DELETE', id: 'a');
    await api.cart(user, method: 'DELETE');
    expect(calls.first.path, endsWith('/v1/auth/signup'));
    expect(calls.first.data['rePassword'], 'placeholder');
    expect(calls[1].path, endsWith('/v1/auth/signin'));
    expect(calls[2].data, {'productId': 'a'});
    expect(calls[3].data, {'count': 3});
    expect(calls[4].path, endsWith('/v2/cart/a'));
    expect(calls[5].path, endsWith('/v2/cart'));
    expect(calls.skip(2).every((r) => r.headers['token'] == 'demo'), isTrue);
  });
}

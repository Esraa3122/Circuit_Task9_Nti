import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';

void main() {
  for (final timeout in [true, false]) {
    test(
      'proxy ${timeout ? "timeout" : "HTML fallback"} switches only via a public GET',
      () async {
        addTearDown(() => directRoute = false);
        final client = Dio();
        final paths = <String>[];
        client.interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              paths.add(o.path);
              expect(o.method, 'GET');
              expect(o.data, isNull);
              expect(o.headers.containsKey('token'), isFalse);
              if (paths.length == 1 && timeout) {
                h.reject(
                  DioException.connectionTimeout(
                    requestOptions: o,
                    timeout: const Duration(seconds: 8),
                  ),
                );
                return;
              }
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: paths.length == 1
                      ? '<html/>'
                      : <String, dynamic>{
                          'metadata': {'numberOfPages': 1},
                          'data': [],
                        },
                ),
              );
            },
          ),
        );
        await DataHome(client: client).readPage(1, allowDirect: true);
        expect(paths, ['/api/v1/products', '$storeHost/api/v1/products']);
        expect(directRoute, isTrue);
      },
    );
  }
}

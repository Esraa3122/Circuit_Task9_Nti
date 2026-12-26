import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:e_commerce_elect/src/core/network/store_connection.dart';

const baseUrl = localDebug
    ? 'http://127.0.0.1:8766/api'
    : localDemo || previewMode || chromeDev
    ? '/api'
    : '$storeHost/api';
Dio newClient() =>
    Dio(
        BaseOptions(
          headers: {
            'Accept': 'application/json',
            if (previewMode) 'X-Circuit-Preview': '1',
            if (localDemo) 'X-Circuit-Demo': '1',
            if (!kIsWeb) 'User-Agent': 'CircuitShop/1.6.3',
          },
          connectTimeout: const Duration(seconds: kIsWeb ? 32 : 18),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: kIsWeb ? null : const Duration(seconds: 20),
        ),
      )
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (chromeDev && directRoute && options.path.startsWith('/api/')) {
              options.path = '$storeHost${options.path}';
            }
            handler.next(options);
          },
        ),
      );

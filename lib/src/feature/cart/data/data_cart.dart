import 'package:dio/dio.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';

class DataCart {
  DataCart(this._client);
  final Dio _client;

  Future<List<BagLine>> cart(
    Shopper user, {
    String method = 'GET',
    String? id,
    int? count,
  }) async {
    final path = id != null && method != 'POST'
        ? '/${Uri.encodeComponent(id)}'
        : '';
    final response = await _client.request(
      '$baseUrl/v2/cart$path',
      options: Options(method: method, headers: {'token': user.token}),
      data: method == 'POST'
          ? {'productId': id}
          : method == 'PUT'
          ? {'count': count}
          : null,
    );
    return parseCart(response.data);
  }

  static List<BagLine> parseCart(Map<String, dynamic> result) {
    if (result['status'] != 'success') {
      throw const ShopError('Could not load your bag.');
    }
    return (result['data']['products'] as List).map((line) {
      final p = line['product'];
      return BagLine(
        ShopProduct(
          id: p['_id'],
          name: p['title'],
          image: p['imageCover'] ?? '',
          price: line['price'] ?? p['price'],
        ),
        line['count'],
      );
    }).toList();
  }
}

import 'package:dio/dio.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';

class DataFav {
  DataFav(this._client);
  final Dio _client;

  static const _wishlistUrl = '$baseUrl/v1/wishlist';

  Future<List<ShopProduct>> wishlist(Shopper shopper) async {
    final response = await _client.get<Map<String, dynamic>>(
      _wishlistUrl,
      options: Options(headers: {'token': shopper.token}),
    );
    final body = response.data;
    if (body?['status'] != 'success' || body?['data'] is! List) {
      throw const ShopError('Could not load your favorites.');
    }
    final products = <String, ShopProduct>{};
    for (final row in body!['data'] as List) {
      if (row == null) continue;
      final id = row['_id'] as String;
      products[id] = ShopProduct(
        id: id,
        name: row['title'],
        image: row['imageCover'] ?? '',
        price: row['price'],
      );
    }
    return products.values.toList();
  }

  // Writes return product IDs, whereas GET returns full product records.

  Future<List<String>> setFavorite(
    Shopper shopper,
    String id, {
    required bool save,
  }) async {
    final response = await _client.request<Map<String, dynamic>>(
      save ? _wishlistUrl : '$_wishlistUrl/${Uri.encodeComponent(id)}',
      options: Options(
        method: save ? 'POST' : 'DELETE',
        headers: {'token': shopper.token},
      ),
      data: save ? {'productId': id} : null,
    );
    final body = response.data;
    if (body?['status'] != 'success' || body?['data'] is! List) {
      throw const ShopError(
        'Could not confirm your favorites. Refresh to check.',
      );
    }
    final ids = List<String>.from(body!['data']).toSet();
    if (ids.contains(id) != save) {
      throw const ShopError('Your favorites changed. Refresh to check.');
    }
    return ids.toList();
  }
}

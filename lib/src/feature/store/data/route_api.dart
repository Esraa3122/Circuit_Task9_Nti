import 'package:dio/dio.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/feature/auth/data/data_auth.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/data/data_cart.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/fav/data/data_fav.dart';

/// A shopper session shares one configured HTTP client across all endpoints.
class RouteApi {
  RouteApi({Dio? client}) : _client = client ?? newClient();
  final Dio _client;
  late final _auth = DataAuth(_client);
  late final _cart = DataCart(_client);
  late final _favorites = DataFav(_client);

  Future<Shopper> authenticate(
    String email,
    String password, {
    String? name,
    String? phone,
  }) => _auth.authenticate(email, password, name: name, phone: phone);

  Future<List<BagLine>> cart(
    Shopper user, {
    String method = 'GET',
    String? id,
    int? count,
  }) => _cart.cart(user, method: method, id: id, count: count);

  Future<List<ShopProduct>> wishlist(Shopper shopper) =>
      _favorites.wishlist(shopper);

  Future<List<String>> setFavorite(
    Shopper shopper,
    String id, {
    required bool save,
  }) => _favorites.setFavorite(shopper, id, save: save);
}

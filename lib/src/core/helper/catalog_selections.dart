import 'dart:convert';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';

/// Per-account local receipts and display preferences.
class CatalogSelections {
  CatalogSelections(this._read, this._write);
  final String? Function(String) _read;
  final Future<bool> Function(String, String) _write;

  String _key(String owner) => 'route.shop.v2.$owner';
  Map<String, dynamic> _data(String owner) =>
      jsonDecode(_read(_key(owner)) ?? '{}');
  List<BagLine> bag(String owner) => [
    for (final p in _data(owner)['bag'] ?? []) BagLine.fromMap(p),
  ];
  List<ShopProduct> favorites(String owner) => [
    for (final p in _data(owner)['saved'] ?? []) ShopProduct.fromMap(p),
  ];
  Profile profile(String owner) => Profile.fromMap(_data(owner)['profile']);
  List<Receipt> orders(String owner) => [
    for (final r in _data(owner)['orders'] ?? []) Receipt.fromMap(r),
  ];

  Future<void> update(
    String owner, {
    List<BagLine>? bag,
    List<ShopProduct>? saved,
    List<Receipt>? orders,
    Profile? profile,
  }) async {
    final next = {
      ..._data(owner),
      'bag': ?bag,
      'saved': ?saved,
      'orders': ?orders,
      'profile': ?profile,
    };
    if (!await _write(_key(owner), jsonEncode(next))) {
      throw StateError('Storage unavailable');
    }
  }
}

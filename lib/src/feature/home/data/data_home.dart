import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import 'package:e_commerce_elect/src/core/network/api_client.dart';
import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';

class DataHome {
  DataHome({Dio? client}) : _client = client ?? newClient();
  final Dio _client;
  static const endpoint = '$baseUrl/v1/products';
  // Never replay signup, sign-in, cart or favorite writes.

  Future<Map<String, dynamic>> readPage(
    int page, {
    bool allowDirect = chromeDev,
  }) async {
    Future<Map<String, dynamic>> read(String url) async {
      final response = await _client.get(
        url,
        queryParameters: {'limit': 50, 'page': page},
        options: Options(receiveTimeout: const Duration(seconds: 12)),
      );
      final body = response.data;
      if (body is! Map<String, dynamic> ||
          body['metadata'] is! Map ||
          body['data'] is! List) {
        throw const FormatException('Invalid catalog');
      }
      return body;
    }

    if (!allowDirect || directRoute) return read(endpoint);
    try {
      return await read('/api/v1/products').timeout(const Duration(seconds: 8));
    } catch (_) {
      final result = await read(
        '$storeHost/api/v1/products',
      ).timeout(const Duration(seconds: 12));
      directRoute = true;
      return result;
    }
  }

  Future<CollectionResult> load() async {
    try {
      final items = <String, StoreProduct>{};
      int pages = 1;
      for (int i = 1; i <= pages; i++) {
        final body = await readPage(i);
        pages = body['metadata']['numberOfPages'] as int;
        for (final row in body['data'] as List) {
          final p = StoreProduct.fromJson(row);
          items[p.id] = p;
        }
      }
      if (localDemo) return (products: items.values.toList(), offline: false);
      // Mix categories so similarly named products don't take over the first screen.
      final groups = <String, List<StoreProduct>>{};
      for (final item in items.values) {
        (groups[item.category] ??= []).add(item);
      }
      final products = <StoreProduct>[];
      while (products.length < items.length) {
        for (final group in groups.values) {
          if (group.isNotEmpty) products.add(group.removeLast());
        }
      }
      return (products: products, offline: false);
    } catch (_) {
      final snapshot =
          jsonDecode(
                await rootBundle.loadString(
                  localDemo
                      ? 'assets/storefront/demo.json'
                      : 'assets/storefront/catalog.json',
                ),
              )
              as List;
      return (
        products: snapshot
            .cast<Map<String, dynamic>>()
            .map(StoreProduct.fromJson)
            .toList(),
        offline: true,
      );
    }
  }
}

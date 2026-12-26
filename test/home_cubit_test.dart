import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_elect/src/feature/home/cubit/home_cubit.dart';
import 'package:e_commerce_elect/src/feature/home/cubit/home_state.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';

import 'storefront_test.dart' show SampleCatalog;

class DelayedCatalog extends DataHome {
  final requests = <Completer<CollectionResult>>[];

  @override
  Future<CollectionResult> load() {
    final request = Completer<CollectionResult>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  test(
    'search, category and price ordering are local and leave the original list intact',
    () async {
      final cubit = HomeCubit(SampleCatalog());
      addTearDown(cubit.close);
      await cubit.load();
      final original = cubit.state.products;
      cubit.category(original.first.category);
      cubit.search('  ${original.first.name.toUpperCase()} ');
      expect(cubit.state.results, contains(original.first));
      expect(
        cubit.state.results.every((p) => p.category == original.first.category),
        isTrue,
      );
      cubit.search('');
      cubit.category('All');
      cubit.sort(CatalogSort.ascending);
      expect(
        cubit.state.results.map((p) => p.price),
        orderedEquals(original.map((p) => p.price).toList()..sort()),
      );
      cubit.sort(CatalogSort.featured);
      expect(cubit.state.results, orderedEquals(original));
    },
  );
  test('retry wins when an earlier request finishes late', () async {
    final catalog = DelayedCatalog();
    final cubit = HomeCubit(catalog);
    addTearDown(cubit.close);
    final early = cubit.load();
    final latest = cubit.load();
    catalog.requests.last.complete(await SampleCatalog().load());
    await latest;
    catalog.requests.first.completeError(StateError('stale failure'));
    await early;
    expect(cubit.state.phase, CatalogPhase.ready);
    expect(cubit.state.results, isNotEmpty);
  });
}

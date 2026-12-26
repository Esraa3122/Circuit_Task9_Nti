import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';

enum CatalogPhase { loading, ready, failed }

enum CatalogSort {
  featured('Featured'),
  ascending('Price: low first'),
  descending('Price: high first');

  const CatalogSort(this.label);
  final String label;
}

class HomeState {
  HomeState({
    required this.phase,
    this.products = const [],
    this.offline = false,
    this.query = '',
    this.category = 'All',
    this.sort = CatalogSort.featured,
  });

  final CatalogPhase phase;
  final List<StoreProduct> products;
  final bool offline;
  final String query, category;
  final CatalogSort sort;

  late final categories = Set<String>.unmodifiable({
    'All',
    ...products.map((p) => p.category),
  });

  bool get searching => query.trim().isNotEmpty;
  late final results = _filter();

  List<StoreProduct> _filter() {
    final q = query.trim().toLowerCase();
    final items = products
        .where(
          (p) =>
              (category == 'All' || p.category == category) &&
              ('${p.name} ${p.brand}'.toLowerCase().contains(q)),
        )
        .toList();
    if (sort != CatalogSort.featured) {
      items.sort(
        (a, b) => sort == CatalogSort.ascending
            ? a.price.compareTo(b.price)
            : b.price.compareTo(a.price),
      );
    }
    return List.unmodifiable(items);
  }

  HomeState refine({String? query, String? category, CatalogSort? sort}) =>
      HomeState(
        phase: phase,
        products: products,
        offline: offline,
        query: query ?? this.query,
        category: category ?? this.category,
        sort: sort ?? this.sort,
      );
}

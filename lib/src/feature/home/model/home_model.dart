import 'package:e_commerce_elect/src/core/model/shop_product.dart';

class StoreProduct extends ShopProduct {
  StoreProduct.fromJson(Map<String, dynamic> m)
    : category = m['category']?['name'] ?? 'Other',
      brand = m['brand']?['name'] ?? '',
      description = m['description'] ?? '',
      rating = m['ratingsAverage'],
      stock = m['quantity'] ?? 0,
      super(
        id: m['_id'],
        name: m['title'],
        price: m['price'],
        image: m['imageCover'] ?? '',
      );
  final String category, brand, description;
  final num? rating;
  final int stock;
  bool get available => stock > 0;
}

// The original Circuit artwork is used only on matching catalog tiles.
// Product details, favorites and bag keep the provider's image and identity.
const featuredTiles = <String, ({String label, String asset})>{
  '6408e43a6406cd15828e8f22': (label: 'EOS M50 Mark II', asset: 'camera'),
  '6408da1c6406cd15828e8f0a': (label: 'Victus 16 Laptop', asset: 'laptop'),
  '6408de536406cd15828e8f10': (label: 'WH-CH510', asset: 'headphones'),
  '6408d2e16406cd15828e8ee6': (label: '43-inch LED TV', asset: 'tv'),
};

List<StoreProduct> featuredOrder(Iterable<StoreProduct> source) {
  final byId = {for (final product in source) product.id: product};
  return [
    for (final id in featuredTiles.keys) ?byId.remove(id),
    ...byId.values,
  ];
}

typedef CollectionResult = ({List<StoreProduct> products, bool offline});

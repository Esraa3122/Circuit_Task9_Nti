class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
  });
  final String id, name, image;
  final num price;

  String formatPrice(num amount) => money(amount);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'price': price,
  };
  factory ShopProduct.fromMap(Map<String, dynamic> m) => ShopProduct(
    id: m['id'],
    name: m['name'],
    image: m['image'],
    price: m['price'],
  );
}

String money(num value) =>
    'EGP ${value.toStringAsFixed(value % 1 == 0 ? 0 : 2)}';

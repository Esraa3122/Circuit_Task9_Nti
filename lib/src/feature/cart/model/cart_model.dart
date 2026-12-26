import 'package:e_commerce_elect/src/core/model/shop_product.dart';

class BagLine extends ShopProduct {
  BagLine(ShopProduct p, this.quantity)
    : super(id: p.id, name: p.name, image: p.image, price: p.price);
  final int quantity;
  num get totalPrice => price * quantity;

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'quantity': quantity};
  factory BagLine.fromMap(Map<String, dynamic> m) =>
      BagLine(ShopProduct.fromMap(m), m['quantity']);
}

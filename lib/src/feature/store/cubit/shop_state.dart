import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';

class ShopState {
  const ShopState({
    this.user,
    this.mobileSaveFailed = false,
    this.bag = const [],
    this.favorites = const [],
    this.orders = const [],
    this.profile = const Profile(),
    this.task,
    this.cartError,
    this.favoritesError,
  });
  final Shopper? user;
  final bool mobileSaveFailed;
  final List<BagLine> bag;
  final List<ShopProduct> favorites;
  final List<Receipt> orders;
  final Profile profile;
  final String? task, cartError, favoritesError;
  bool get working => task != null;
  int get count => bag.fold(0, (n, item) => n + item.quantity);
  num get total => bag.fold<num>(0, (sum, item) => sum + item.totalPrice);

  bool saved(String id) => favorites.any((item) => item.id == id);

  // A successful collection update clears only its own error.
  ShopState copyWith({
    String? task,
    bool idle = false,
    List<BagLine>? bag,
    List<ShopProduct>? favorites,
    List<Receipt>? orders,
    Profile? profile,
    String? cartError,
    String? favoritesError,
  }) => ShopState(
    user: user,
    profile: profile ?? this.profile,
    mobileSaveFailed: profile == null && mobileSaveFailed,
    task: idle ? null : task ?? this.task,
    bag: bag == null ? this.bag : List.unmodifiable(bag),
    favorites: favorites == null
        ? this.favorites
        : List.unmodifiable(favorites),
    orders: orders == null ? this.orders : List.unmodifiable(orders),
    cartError: bag != null ? null : cartError ?? this.cartError,
    favoritesError: favorites != null
        ? null
        : favoritesError ?? this.favoritesError,
  );
}

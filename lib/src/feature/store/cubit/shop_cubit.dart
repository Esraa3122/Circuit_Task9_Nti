import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/core/helper/catalog_selections.dart';
import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/network/store_connection.dart';
import 'package:e_commerce_elect/src/feature/auth/model/shopper_model.dart';
import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/home/model/home_model.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/profile/data/data_profile.dart';
import 'package:e_commerce_elect/src/feature/profile/model/profile_model.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_state.dart';
import 'package:e_commerce_elect/src/feature/store/data/route_api.dart';

enum ShopAction {
  save,
  add,
  remove,
  delete,
  clear;

  String taskFor(String id) => '$name/$id';
}

class ShopCubit extends Cubit<ShopState> {
  ShopCubit({RouteApi? api, CatalogSelections? storage})
    : api = api ?? RouteApi(),
      storage = storage ?? Cash.selections,
      super(const ShopState());
  final RouteApi api;
  final CatalogSelections storage;
  late final _profiles = DataProfile(storage);
  Shopper? get user => state.user;
  Shopper get _signedIn =>
      user ?? (throw const ShopError('Sign in to continue.'));

  String _keyFor(Shopper shopper) =>
      (localDemo ? 'demo:' : '') + shopper.email.trim().toLowerCase();

  String get owner => _keyFor(_signedIn);
  Profile get profile => state.profile;
  List<BagLine> get bag => state.bag;
  List<ShopProduct> get favorites => state.favorites;
  List<Receipt> get orders => state.orders;
  String? get cartError => state.cartError;
  String? get favoritesError => state.favoritesError;
  String? get task => state.task;
  bool get working => state.working;
  int get count => state.count;
  num get total => state.total;

  bool saved(String id) => state.saved(id);

  void _publish(ShopState next) {
    if (!isClosed) emit(next);
  }

  Future<void> updateProfile(Profile value) => _run('profile', () async {
    await _profiles.save(owner, value);
    _publish(state.copyWith(profile: value, orders: storage.orders(owner)));
  });

  Future<T> _run<T>(String key, Future<T> Function() action) async {
    if (working || isClosed) {
      throw const ShopError('Please wait for the current action.');
    }
    emit(state.copyWith(task: key));
    try {
      return await action();
    } finally {
      _publish(state.copyWith(idle: true));
    }
  }

  Future<void> signIn(
    String email,
    String password, {
    String? name,
    String? phone,
    String? recoveredMobile,
  }) => _run('account', () async {
    final shopper = await api.authenticate(
      email,
      password,
      name: name,
      phone: phone,
    );
    if (shopper.token.trim().isEmpty) {
      throw const ShopError('Sign in again to continue.');
    }

    if (isClosed) return;
    final key = _keyFor(shopper);
    final sameAccount =
        shopper.email.trim().toLowerCase() == email.trim().toLowerCase();
    final submitted = name == null ? recoveredMobile : phone;
    final result = await _profiles.load(
      owner: key,
      remote: shopper.phone,
      submitted: sameAccount ? submitted : null,
    );
    if (isClosed) return;
    emit(
      ShopState(
        user: shopper,
        task: task,
        profile: result.profile,
        mobileSaveFailed: result.saveFailed,
        orders: List.unmodifiable(storage.orders(key)),
      ),
    );
    await Future.wait([_fetch(), _fetchFavorites()]);
  });

  Future<void> _fetchFavorites() async {
    try {
      final saved = await api.wishlist(_signedIn);
      _publish(state.copyWith(favorites: saved));
    } catch (e) {
      _publish(state.copyWith(favoritesError: explain(e)));
    }
  }

  Future<void> refreshFavorites() => _run('favorites', _fetchFavorites);

  Future<void> _toggleFavorite(ShopProduct item, bool save) async {
    final shopper = _signedIn;
    if (favoritesError != null) {
      throw const ShopError(
        'Open Favorites and refresh before making changes.',
      );
    }
    try {
      final ids = await api.setFavorite(shopper, item.id, save: save);
      final known = {for (final p in favorites) p.id: p, item.id: item};
      // A different session may have saved another product since sign-in.
      final updated = ids.every(known.containsKey)
          ? [for (final id in ids) known[id]!]
          : await api.wishlist(shopper);
      _publish(state.copyWith(favorites: updated));
    } catch (e) {
      _publish(state.copyWith(favoritesError: explain(e)));
      rethrow;
    }
  }

  Future<void> _fetch() async {
    try {
      final lines = await api.cart(_signedIn);
      _publish(state.copyWith(bag: lines));
    } catch (e) {
      _publish(state.copyWith(cartError: explain(e)));
    }
  }

  Future<void> refresh() => _run('refresh', _fetch);

  void logout() {
    if (!working) _publish(const ShopState());
  }

  Future<String> apply(ShopProduct p, ShopAction action) =>
      _run(action.taskFor(p.id), () async {
        final shopper = _signedIn;
        if (action == ShopAction.save) {
          final remove = saved(p.id);
          await _toggleFavorite(p, !remove);
          return remove ? 'Removed from favorites' : 'Saved to favorites';
        }
        if (cartError != null) {
          throw const ShopError('Open Bag and refresh before making changes.');
        }
        final current =
            bag.where((item) => item.id == p.id).firstOrNull?.quantity ?? 0;
        final int next = switch (action) {
          ShopAction.add => current + 1,
          ShopAction.remove => current - 1,
          ShopAction.delete || ShopAction.clear => 0,
          ShopAction.save => throw StateError('Unexpected favorite operation'),
        };
        if (action == ShopAction.add && p is StoreProduct && next > p.stock) {
          throw const ShopError('No more stock available.');
        }
        try {
          final updated = await api.cart(
            shopper,
            method: next <= 0
                ? 'DELETE'
                : current == 0
                ? 'POST'
                : 'PUT',
            id: action == ShopAction.clear ? null : p.id,
            count: next,
          );
          _publish(state.copyWith(bag: updated));
        } catch (e) {
          _publish(state.copyWith(cartError: explain(e)));
          rethrow;
        }
        return action == ShopAction.clear
            ? 'Bag cleared'
            : next <= 0
            ? 'Removed from bag'
            : current == 0
            ? 'Added to bag'
            : 'Quantity updated to $next';
      });

  Future<Receipt> checkout({
    required DemoPayment payment,
  }) => _run('checkout', () async {
    final shopper = _signedIn;
    if (bag.isEmpty || cartError != null) {
      throw const ShopError('Review your bag first.');
    }
    final lines = List<BagLine>.of(bag);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (payment.rejected) {
      throw const ShopError(
        'Demo payment declined. Your bag is unchanged. Check the test details or choose another method.',
      );
    }
    final now = DateTime.now();
    final order = Receipt(
      'C-${now.microsecondsSinceEpoch.toRadixString(36).toUpperCase()}',
      lines,
      now,
      method: payment.method,
    );
    final history = [order, ...orders];
    final current = await api.cart(shopper);
    _publish(state.copyWith(bag: current));
    if (current.length != lines.length ||
        !lines.every(
          (p) => current.any(
            (x) =>
                x.id == p.id && x.quantity == p.quantity && x.price == p.price,
          ),
        )) {
      throw const ShopError(
        'Your bag changed. Review the updated total before paying.',
      );
    }
    try {
      final after = await api.cart(shopper, method: 'DELETE');
      _publish(state.copyWith(bag: after));
      if (after.isNotEmpty) {
        throw const ShopError('Bag was not cleared. Please refresh.');
      }
    } catch (e) {
      _publish(state.copyWith(cartError: explain(e)));
      rethrow;
    }
    try {
      await storage.update(owner, orders: history);
    } catch (_) {
      throw const ShopError(
        'Demo bag cleared, but the receipt could not be saved. No money was charged.',
      );
    }
    _publish(state.copyWith(orders: history));
    return order;
  });
}
